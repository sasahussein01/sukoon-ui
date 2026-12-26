// Sukoon UI v22 — smart notifications, live activities, notification
// studio/codegen, music app kit.
//
// NOTE: imports the v22 sources directly because the public exports
// in lib/sukoon_ui.dart are added by the parent integration step;
// after that, these can switch to package:sukoon_ui/sukoon_ui.dart.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v21/sukoon_media_notif_v21.dart';
import 'package:sukoon_ui/src/sukoon/v22/sukoon_live_activities_v22.dart';
import 'package:sukoon_ui/src/sukoon/v22/sukoon_music_app_v22.dart';
import 'package:sukoon_ui/src/sukoon/v22/sukoon_notification_studio_v22.dart';
import 'package:sukoon_ui/src/sukoon/v22/sukoon_smart_notifications_v22.dart';

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: SizedBox(width: 390, height: 844, child: child),
  ),
);

SukoonSmartNotification _n(
  String id,
  String app,
  String channel,
  int minutesAgo, {
  SukoonNotificationImportance importance = SukoonNotificationImportance.normal,
  bool read = false,
}) => SukoonSmartNotification(
  id: id,
  appName: app,
  title: 'عنوان $id',
  body: 'نص $id',
  channelId: channel,
  importance: importance,
  receivedAt: DateTime(2026, 12, 26, 9).subtract(Duration(minutes: minutesAgo)),
  isRead: read,
);

void main() {
  group('v22 auto-grouping + morning summary', () {
    final List<SukoonSmartNotification> items = <SukoonSmartNotification>[
      _n('m1', 'سكون', 'messages', 5),
      _n('m2', 'سكون', 'messages', 10),
      _n('m3', 'سكون', 'messages', 15, read: true),
      _n('m4', 'سكون', 'messages', 20),
      _n('p1', 'متجر', 'promo', 30),
      _n(
        'c1',
        'الهاتف',
        'calls',
        2,
        importance: SukoonNotificationImportance.max,
      ),
    ];

    test('bursts collapse, singles survive, newest first', () {
      final List<SukoonNotificationGroup> groups = SukoonAutoGrouper.group(
        items,
      );
      // 4 messages -> 1 group; promo + call stay single.
      expect(groups.length, 3);
      final SukoonNotificationGroup messages = groups.firstWhere(
        (SukoonNotificationGroup g) => g.channelId == 'messages',
      );
      expect(messages.items.length, 4);
      expect(messages.unreadCount, 3);
      expect(messages.latest.id, 'm1');
      expect(messages.summaryTitle, contains('4'));
      // Call (2 min ago) is the newest group overall.
      expect(groups.first.latest.id, 'c1');
      expect(groups.first.isSingle, isTrue);
    });

    test('minGroupSize is respected', () {
      final List<SukoonNotificationGroup> groups = SukoonAutoGrouper.group(
        items,
        minGroupSize: 5,
      );
      expect(groups.length, items.length);
      expect(groups.every((SukoonNotificationGroup g) => g.isSingle), isTrue);
    });

    test('morning summary counts and highlights urgent first', () {
      final SukoonMorningSummary s = SukoonMorningSummary.build(
        items,
        date: DateTime(2026, 12, 26, 8),
        quietHeld: 4,
      );
      expect(s.total, 6);
      expect(s.unread, 5);
      expect(s.groupCount, 3);
      expect(s.quietHeld, 4);
      expect(s.highlights.length, 3);
      expect(s.highlights.first, contains('الهاتف'));
      expect(s.isCalm, isFalse);
    });
  });

  group('v22 channel rules', () {
    const SukoonChannelRule rule = SukoonChannelRule(channelId: 'messages');
    final SukoonSmartNotification normal = _n('x', 'سكون', 'messages', 0);
    final SukoonSmartNotification urgent = _n(
      'u',
      'الهاتف',
      'calls',
      0,
      importance: SukoonNotificationImportance.max,
    );

    test('quiet window wraps midnight', () {
      expect(rule.isQuietAt(DateTime(2026, 12, 26, 23, 30)), isTrue);
      expect(rule.isQuietAt(DateTime(2026, 12, 26, 3)), isTrue);
      expect(rule.isQuietAt(DateTime(2026, 12, 26, 7)), isFalse);
      expect(rule.isQuietAt(DateTime(2026, 12, 26, 12)), isFalse);
      const SukoonChannelRule off = SukoonChannelRule(
        channelId: 'x',
        quietStartHour: 0,
        quietEndHour: 0,
      );
      expect(off.isQuietAt(DateTime(2026, 12, 26, 3)), isFalse);
    });

    test('quiet hours digest or silence; urgent breaks through', () {
      final DateTime night = DateTime(2026, 12, 26, 2);
      expect(
        SukoonChannelRuleEngine.decide(item: normal, rule: rule, now: night),
        SukoonDeliveryDecision.digest,
      );
      expect(
        SukoonChannelRuleEngine.decide(
          item: normal,
          rule: rule.copyWith(digest: false),
          now: night,
        ),
        SukoonDeliveryDecision.silence,
      );
      expect(
        SukoonChannelRuleEngine.decide(item: urgent, rule: rule, now: night),
        SukoonDeliveryDecision.deliver,
      );
      expect(
        SukoonChannelRuleEngine.decide(
          item: urgent,
          rule: rule.copyWith(allowUrgent: false),
          now: night,
        ),
        SukoonDeliveryDecision.digest,
      );
    });

    test('hourly cap and burst grouping', () {
      final DateTime noon = DateTime(2026, 12, 26, 12);
      expect(
        SukoonChannelRuleEngine.decide(item: normal, rule: rule, now: noon),
        SukoonDeliveryDecision.deliver,
      );
      expect(
        SukoonChannelRuleEngine.decide(
          item: normal,
          rule: rule,
          now: noon,
          deliveredThisHour: rule.maxPerHour,
        ),
        SukoonDeliveryDecision.digest,
      );
      expect(
        SukoonChannelRuleEngine.decide(
          item: normal,
          rule: rule,
          now: noon,
          sameChannelPending: 2,
        ),
        SukoonDeliveryDecision.group,
      );
      expect(
        SukoonChannelRuleEngine.decide(
          item: normal,
          rule: rule.copyWith(autoGroup: false),
          now: noon,
          sameChannelPending: 5,
        ),
        SukoonDeliveryDecision.deliver,
      );
    });
  });

  group('v22 live priority engine', () {
    SukoonLiveActivityState act(
      String id,
      SukoonLiveKind kind,
      int minutesAgo,
    ) => SukoonLiveActivityState(
      id: id,
      kind: kind,
      title: id,
      startedAt: DateTime(
        2026,
        12,
        26,
        12,
      ).subtract(Duration(minutes: minutesAgo)),
    );

    final List<SukoonLiveActivityState> all = <SukoonLiveActivityState>[
      act('song', SukoonLiveKind.media, 2),
      act('order', SukoonLiveKind.delivery, 24),
      act('run', SukoonLiveKind.workout, 16),
      act('call', SukoonLiveKind.call, 3),
    ];

    test('call always first, delivery leads by default', () {
      final List<SukoonLiveActivityState> ranked =
          SukoonLivePriorityEngine.rank(all);
      expect(ranked.map((SukoonLiveActivityState a) => a.id).toList(), <String>[
        'call',
        'order',
        'song',
        'run',
      ]);
    });

    test('learned media outranks delivery/workout but never call', () {
      final List<SukoonLiveActivityState> ranked =
          SukoonLivePriorityEngine.rank(
            all,
            learnedWeights: const <SukoonLiveKind, double>{
              SukoonLiveKind.media: 1.0,
              SukoonLiveKind.delivery: 1.0,
              SukoonLiveKind.workout: 1.0,
              SukoonLiveKind.call: 1.0,
            },
          );
      expect(ranked.first.id, 'call');
      // Without a call in the mix, learned media leads.
      final List<SukoonLiveActivityState> noCall =
          SukoonLivePriorityEngine.rank(
            all.where((SukoonLiveActivityState a) => a.id != 'call').toList(),
            learnedWeights: const <SukoonLiveKind, double>{
              SukoonLiveKind.media: 0.8,
            },
          );
      expect(noCall.first.id, 'song');
      expect(SukoonLivePriorityEngine.explainAr(ranked), contains('المكالمة'));
    });

    test('ranking is deterministic and does not mutate input', () {
      final List<SukoonLiveActivityState> copy =
          List<SukoonLiveActivityState>.of(all);
      final List<String> a = SukoonLivePriorityEngine.rank(all)
          .map((SukoonLiveActivityState x) => x.id)
          .toList();
      final List<String> b = SukoonLivePriorityEngine.rank(
        all.reversed.toList(),
      ).map((SukoonLiveActivityState x) => x.id).toList();
      expect(a, b);
      expect(all, copy);
    });
  });

  group('v22 native code generator', () {
    const SukoonNotificationDraft media = SukoonNotificationDraft(
      kind: SukoonDesignerKind.media,
      title: 'ليل "الزيتون"',
      body: r'فرقة $الساحل',
      channelId: 'music',
      importance: SukoonNotificationImportance.low,
      actions: <String>['السابق', 'التالي'],
    );

    test('kotlin has channel, importance, MediaStyle, actions, escapes', () {
      final String code = SukoonNativeCodeGenerator.androidKotlin(media);
      expect(code, contains('NotificationChannel'));
      expect(code, contains('"music"'));
      expect(code, contains('IMPORTANCE_LOW'));
      expect(code, contains('MediaStyle'));
      expect(code, contains('CATEGORY_TRANSPORT'));
      expect(code, contains('addAction'));
      expect(code, contains('السابق'));
      // Quote and dollar are escaped for Kotlin string templates.
      expect(code, contains(r'ليل \"الزيتون\"'));
      expect(code, contains(r'فرقة \$الساحل'));
    });

    test('swift has category, actions, interruption, Now Playing', () {
      final String code = SukoonNativeCodeGenerator.iosSwift(media);
      expect(code, contains('UNMutableNotificationContent'));
      expect(code, contains('categoryIdentifier = "music"'));
      expect(code, contains('UNNotificationAction'));
      expect(code, contains('interruptionLevel = .passive'));
      expect(code, contains('MPNowPlayingInfoCenter'));
      expect(code, contains(r'ليل \"الزيتون\"'));
    });

    test('flutter dart has draft, channel, importance, actions', () {
      final String code = SukoonNativeCodeGenerator.flutterDart(media);
      expect(code, contains('SukoonNotificationDraft'));
      expect(code, contains("channelId: 'music'"));
      expect(code, contains('SukoonNotificationImportance.low'));
      expect(code, contains('السابق'));
      expect(code, contains('SukoonMediaNotificationCard'));
    });

    test('call + progress kinds map to platform styles', () {
      const SukoonNotificationDraft call = SukoonNotificationDraft(
        kind: SukoonDesignerKind.call,
        title: 'أمّي',
        channelId: 'calls',
        importance: SukoonNotificationImportance.max,
      );
      expect(
        SukoonNativeCodeGenerator.androidKotlin(call),
        contains('CATEGORY_CALL'),
      );
      expect(
        SukoonNativeCodeGenerator.iosSwift(call),
        contains('interruptionLevel = .critical'),
      );
      const SukoonNotificationDraft progress = SukoonNotificationDraft(
        kind: SukoonDesignerKind.progress,
        channelId: 'downloads',
        progress: 0.62,
      );
      expect(
        SukoonNativeCodeGenerator.androidKotlin(progress),
        contains('setProgress(100, 62, false)'),
      );
    });
  });

  group('v22 music controller', () {
    test('play/pause/next/previous/seek/toggles', () {
      final SukoonMusicController c = SukoonMusicController();
      addTearDown(c.dispose);
      expect(c.currentIndex, 0);
      expect(c.isPlaying, isFalse);
      c.play();
      expect(c.isPlaying, isTrue);
      c.pause();
      expect(c.isPlaying, isFalse);

      c.next();
      expect(c.currentIndex, 1);
      expect(c.positionSeconds, 0);
      c.seek(30);
      expect(c.positionSeconds, 30);
      // Previous past 3s restarts instead of going back.
      c.previous();
      expect(c.currentIndex, 1);
      expect(c.positionSeconds, 0);
      c.previous();
      expect(c.currentIndex, 0);
      // Seek clamps to the track.
      c.seek(99999);
      expect(c.positionSeconds, c.current.durationSeconds.toDouble());

      c.toggleShuffle();
      expect(c.shuffle, isTrue);
      c.toggleRepeat();
      expect(c.repeat, isTrue);
      expect(c.queue.length, c.tracks.length - 1);
    });

    test('shuffle next never repeats the current track', () {
      final SukoonMusicController c = SukoonMusicController(randomSeed: 7);
      addTearDown(c.dispose);
      c.toggleShuffle();
      int last = c.currentIndex;
      for (int i = 0; i < 20; i++) {
        c.next();
        expect(c.currentIndex, isNot(last));
        last = c.currentIndex;
      }
    });

    test('tick advances, repeats, auto-nexts, stops at queue end', () {
      final SukoonMusicController c = SukoonMusicController(
        tracks: const <SukoonTrack>[
          SukoonTrack(id: 'a', title: 'أ', artist: 'فنان', durationSeconds: 10),
          SukoonTrack(id: 'b', title: 'ب', artist: 'فنان', durationSeconds: 10),
        ],
      );
      addTearDown(c.dispose);
      c.tick(5); // paused: no-op
      expect(c.positionSeconds, 0);
      c.play();
      c.tick(4);
      expect(c.positionSeconds, 4);
      c.toggleRepeat();
      c.tick(10); // wraps into repeat
      expect(c.currentIndex, 0);
      expect(c.positionSeconds, 0);
      expect(c.isPlaying, isTrue);
      c.toggleRepeat();
      c.tick(10); // auto-next
      expect(c.currentIndex, 1);
      expect(c.isPlaying, isTrue);
      c.tick(10); // end of queue: stops
      expect(c.isPlaying, isFalse);
      expect(c.positionSeconds, 10);
    });
  });

  group('v22 widget smoke', () {
    testWidgets('smart notification center pumps demo data', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(const SukoonSmartNotificationCenter()));
      await tester.pump();
      expect(find.text('مركز الإشعارات الذكي'), findsOneWidget);
      expect(find.text('صباح الخير'), findsOneWidget);
      expect(find.textContaining('مجموعات'), findsWidgets);
    });

    testWidgets('morning summary card pumps standalone', (
      WidgetTester tester,
    ) async {
      bool opened = false;
      await tester.pumpWidget(
        _host(
          ListView(
            children: <Widget>[
              SukoonMorningSummaryCard(
                summary: SukoonMorningSummary.build(<SukoonSmartNotification>[
                  _n('m1', 'سكون', 'messages', 5),
                ], quietHeld: 2),
                onOpen: () => opened = true,
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('صباح الخير'), findsOneWidget);
      await tester.tap(find.text('صباح الخير'));
      expect(opened, isTrue);
    });

    testWidgets('multi live island pumps ranked rows', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(ListView(children: const <Widget>[SukoonMultiLiveIsland()])),
      );
      await tester.pump();
      expect(find.text('أمّي'), findsWidgets);
      expect(find.text('ليل الزيتون'), findsWidgets);
      expect(find.textContaining('المكالمة أولًا'), findsOneWidget);
    });

    testWidgets('notification studio pumps editor + code tabs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(const SukoonNotificationStudioV22()));
      await tester.pump();
      expect(find.text('استوديو الإشعارات'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('iOS Swift'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Android Kotlin'), findsOneWidget);
      expect(find.text('iOS Swift'), findsOneWidget);
    });

    testWidgets('music player app pumps library + now playing', (
      WidgetTester tester,
    ) async {
      final SukoonMusicController controller = SukoonMusicController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(SukoonMusicPlayerApp(controller: controller)),
      );
      await tester.pump();
      expect(find.text('سكون ميوزك'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('المكتبة'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text('المكتبة'), findsOneWidget);
      expect(find.text('ليل الزيتون'), findsWidgets);
      // Unmount so the simulated-playback timer is cancelled.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
