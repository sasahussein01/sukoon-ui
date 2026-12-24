// Sukoon UI v5 (part B) tests: gamification, habits, pomodoro,
// kanban, sortable table, signature/drawing, waveform, offline banner,
// haptic patterns, sound composer, and the screen-generator CLI.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: SukoonIslandHost(
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group('SukoonPomodoroController', () {
    test('advance only moves while running; phases cycle', () {
      final List<SukoonPomodoroPhase> finished = <SukoonPomodoroPhase>[];
      final SukoonPomodoroController c = SukoonPomodoroController(
        focusDuration: const Duration(minutes: 25),
        shortBreakDuration: const Duration(minutes: 5),
        longBreakDuration: const Duration(minutes: 15),
        cyclesBeforeLongBreak: 2,
        onPhaseComplete: finished.add,
      );
      addTearDown(c.dispose);

      c.advance(const Duration(minutes: 5));
      expect(c.remaining, const Duration(minutes: 25)); // paused: no-op

      c.start();
      c.advance(const Duration(minutes: 10));
      expect(c.remaining, const Duration(minutes: 15));
      expect(c.fraction, closeTo(0.4, 0.001));

      c.pause();
      c.advance(const Duration(minutes: 10));
      expect(c.remaining, const Duration(minutes: 15));

      c.start();
      c.advance(const Duration(minutes: 15));
      expect(c.phase, SukoonPomodoroPhase.shortBreak);
      expect(c.remaining, const Duration(minutes: 5));
      expect(c.completedFocusSessions, 1);
      expect(finished, <SukoonPomodoroPhase>[SukoonPomodoroPhase.focus]);

      // Overshoot carries across phases: break (5) + focus (25) + 1.
      c.advance(const Duration(minutes: 31));
      expect(c.phase, SukoonPomodoroPhase.longBreak);
      // 5 (break) + 25 (focus) consumed, 1 minute into the long break.
      expect(c.remaining, const Duration(minutes: 14));
      expect(c.completedFocusSessions, 2);
      expect(c.cycleProgress, 2);
    });

    test('skip and reset', () {
      final SukoonPomodoroController c = SukoonPomodoroController(
        focusDuration: const Duration(minutes: 1),
      );
      addTearDown(c.dispose);
      c.skip();
      expect(c.phase, SukoonPomodoroPhase.shortBreak);
      expect(c.completedFocusSessions, 1);
      c.reset();
      expect(c.phase, SukoonPomodoroPhase.focus);
      expect(c.remaining, const Duration(minutes: 1));
      expect(c.completedFocusSessions, 0);
      expect(c.isRunning, isFalse);
    });
  });

  group('SukoonHabit streaks', () {
    final DateTime today = DateTime(2026, 12, 24);
    DateTime daysAgo(int n) => today.subtract(Duration(days: n));

    test('consecutive days ending today', () {
      final SukoonHabit h = SukoonHabit(
        id: 'read',
        title: 'قراءة',
        doneDays: <DateTime>{daysAgo(0), daysAgo(1), daysAgo(2), daysAgo(4)},
      );
      expect(h.streak(today: today), 3);
    });

    test('not-yet-done today keeps yesterday streak alive', () {
      final SukoonHabit h = SukoonHabit(
        id: 'read',
        title: 'قراءة',
        doneDays: <DateTime>{daysAgo(1), daysAgo(2)},
      );
      expect(h.streak(today: today), 2);
    });

    test('gap breaks the streak; toggle round-trips', () {
      SukoonHabit h = SukoonHabit(
        id: 'read',
        title: 'قراءة',
        doneDays: <DateTime>{daysAgo(3), daysAgo(4)},
      );
      expect(h.streak(today: today), 0);
      h = h.toggled(today);
      expect(h.isDoneOn(today), isTrue);
      expect(h.streak(today: today), 1);
      h = h.toggled(today);
      expect(h.isDoneOn(today), isFalse);
    });
  });

  testWidgets('gamification + habit tracker render and toggle', (
    WidgetTester tester,
  ) async {
    SukoonHabit? toggledHabit;
    DateTime? toggledDay;
    final DateTime today = DateTime(2026, 12, 24); // Thursday
    await tester.pumpWidget(
      _wrap(
        Column(
          children: <Widget>[
            const SukoonXpBar(level: 7, xp: 340, xpForNextLevel: 500),
            const SukoonLevelRing(level: 7, fraction: 0.68),
            const SukoonStreakFlame(count: 12),
            const SukoonBadgeChip(
              achievement: SukoonAchievement(
                id: 'a',
                title: 'أول خطوة',
                unlocked: true,
              ),
            ),
            SukoonHabitTracker(
              today: today,
              habits: <SukoonHabit>[
                SukoonHabit(
                  id: 'read',
                  title: 'قراءة',
                  doneDays: <DateTime>{today},
                ),
              ],
              onToggle: (SukoonHabit h, DateTime d) {
                toggledHabit = h;
                toggledDay = d;
              },
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('المستوى 7'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('أول خطوة'), findsOneWidget);
    expect(find.text('قراءة'), findsOneWidget);

    // Tap today's dot (Thursday = 6th dot of a Saturday-start week).
    final Finder dots = find.byType(GestureDetector);
    await tester.tap(dots.at(dots.evaluate().length - 2));
    expect(toggledHabit?.id, 'read');
    expect(toggledDay, isNotNull);
  });

  testWidgets('achievements sheet lists locked and unlocked', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SukoonAchievementsSheet(
          achievements: <SukoonAchievement>[
            SukoonAchievement(
              id: 'locked',
              title: 'بطل التركيز',
              description: 'أكمل ١٠ جلسات تركيز',
              progress: 0.4,
            ),
            SukoonAchievement(id: 'open', title: 'أول خطوة', unlocked: true),
          ],
        ),
      ),
    );
    expect(find.text('الإنجازات'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('أول خطوة'), findsOneWidget);
    expect(find.text('بطل التركيز'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('focus timer runs, pauses and resets', (
    WidgetTester tester,
  ) async {
    final SukoonPomodoroController controller = SukoonPomodoroController(
      focusDuration: const Duration(minutes: 1),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(_wrap(SukoonFocusTimer(controller: controller)));
    expect(find.text('01:00'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('ابدأ'));
    await tester.pump(); // build starts the periodic timer
    await tester.pump(const Duration(seconds: 2));
    expect(controller.isRunning, isTrue);
    expect(controller.remaining, lessThan(const Duration(minutes: 1)));
    await tester.tap(find.bySemanticsLabel('إيقاف مؤقت'));
    await tester.pump();
    expect(controller.isRunning, isFalse);
    await tester.tap(find.bySemanticsLabel('إعادة'));
    await tester.pump();
    expect(controller.remaining, const Duration(minutes: 1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('kanban drag moves a card between columns', (
    WidgetTester tester,
  ) async {
    String? movedCard;
    String? fromColumn;
    String? toColumn;
    await tester.pumpWidget(
      _wrap(
        SukoonKanbanBoard(
          height: 360,
          columns: const <SukoonKanbanColumn>[
            SukoonKanbanColumn(
              id: 'todo',
              title: 'للتنفيذ',
              cards: <SukoonKanbanCard>[
                SukoonKanbanCard(id: 'c1', title: 'تصميم الشاشة'),
              ],
            ),
            SukoonKanbanColumn(id: 'doing', title: 'قيد التنفيذ'),
          ],
          onMove: (SukoonKanbanCard card, String from, String to, int index) {
            movedCard = card.id;
            fromColumn = from;
            toColumn = to;
          },
        ),
      ),
    );
    await tester.pump();

    final Offset cardCenter = tester.getCenter(find.text('تصميم الشاشة'));
    final Offset target =
        tester.getCenter(find.text('قيد التنفيذ')) + const Offset(0, 90);
    final TestGesture gesture = await tester.startGesture(cardCenter);
    await tester.pump(const Duration(milliseconds: 600)); // long-press
    await gesture.moveTo(target);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pump();

    expect(movedCard, 'c1');
    expect(fromColumn, 'todo');
    expect(toColumn, 'doing');
  });

  testWidgets('sortable table sorts asc then desc, numeric aware', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SukoonSortableTable(
          columns: <SukoonTableColumn>[
            SukoonTableColumn(label: 'الاسم'),
            SukoonTableColumn(label: 'النقاط', numeric: true),
          ],
          rows: <List<String>>[
            <String>['سارة', '90'],
            <String>['أحمد', '120'],
            <String>['ليلى', '75'],
          ],
        ),
      ),
    );
    double topOf(String text) => tester.getTopLeft(find.text(text)).dy;

    await tester.tap(find.text('النقاط'));
    await tester.pump();
    // Ascending numeric: 75 (ليلى) < 90 (سارة) < 120 (أحمد).
    expect(topOf('ليلى') < topOf('سارة'), isTrue);
    expect(topOf('سارة') < topOf('أحمد'), isTrue);

    await tester.tap(find.text('النقاط'));
    await tester.pump();
    expect(topOf('أحمد') < topOf('سارة'), isTrue);
    expect(topOf('سارة') < topOf('ليلى'), isTrue);
  });

  testWidgets('signature pad captures strokes, exports, undoes', (
    WidgetTester tester,
  ) async {
    final SukoonSignatureController controller = SukoonSignatureController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_wrap(SukoonSignaturePad(controller: controller)));
    expect(find.text('وقّع هنا'), findsOneWidget);

    final Finder pad = find.descendant(
      of: find.byType(SukoonSignaturePad),
      matching: find.byType(CustomPaint),
    );
    await tester.drag(pad, const Offset(120, 30));
    await tester.pump();
    expect(controller.isEmpty, isFalse);
    expect(controller.points.first.length, greaterThan(1));

    final Map<String, dynamic> json =
        jsonDecode(controller.toJson()) as Map<String, dynamic>;
    expect((json['strokes'] as List<dynamic>).length, 1);

    await tester.tap(find.bySemanticsLabel('تراجع'));
    await tester.pump();
    expect(controller.isEmpty, isTrue);
  });

  testWidgets('drawing canvas renders palette and draws', (
    WidgetTester tester,
  ) async {
    List<SukoonStroke> strokes = <SukoonStroke>[];
    await tester.pumpWidget(
      _wrap(
        SukoonDrawingCanvas(onChanged: (List<SukoonStroke> s) => strokes = s),
      ),
    );
    await tester.drag(
      find.descendant(
        of: find.byType(SukoonDrawingCanvas),
        matching: find.byType(CustomPaint),
      ),
      const Offset(80, 40),
    );
    await tester.pump();
    expect(strokes, isNotEmpty);
  });

  testWidgets('waveform player toggles and scrubs', (
    WidgetTester tester,
  ) async {
    bool? requestedPlay;
    double? seeked;
    await tester.pumpWidget(
      _wrap(
        SukoonWaveformPlayer(
          amplitudes: List<double>.generate(24, (int i) => 0.3 + (i % 5) / 8),
          duration: const Duration(seconds: 30),
          onPlayPause: (bool v) => requestedPlay = v,
          onSeek: (double f) => seeked = f,
        ),
      ),
    );
    expect(find.text('00:30'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('تشغيل'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(requestedPlay, isTrue);
    expect(find.bySemanticsLabel('إيقاف'), findsOneWidget);

    // Scrub: tap the waveform (RTL: start is the right edge).
    final Finder wave = find.descendant(
      of: find.byType(SukoonWaveformPlayer),
      matching: find.byType(CustomPaint),
    );
    final Rect rect = tester.getRect(wave);
    await tester.tapAt(Offset(rect.right - 4, rect.center.dy));
    await tester.pump();
    expect(seeked, isNotNull);
    expect(seeked!, lessThan(0.2)); // near the start in RTL

    await tester.tap(find.bySemanticsLabel('إيقاف'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('offline banner shows queue and retry, hides when synced', (
    WidgetTester tester,
  ) async {
    bool retried = false;
    Widget banner(SukoonSyncStatus status) => _wrap(
      SukoonOfflineBanner(
        status: status,
        queuedCount: 3,
        onRetry: () => retried = true,
      ),
    );
    await tester.pumpWidget(banner(SukoonSyncStatus.offline));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('غير متصل'), findsOneWidget);
    expect(find.textContaining('3'), findsOneWidget);
    await tester.tap(find.text('إعادة المحاولة'));
    expect(retried, isTrue);

    await tester.pumpWidget(banner(SukoonSyncStatus.synced));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('غير متصل'), findsNothing);
  });

  group('SukoonHaptics', () {
    tearDown(() {
      SukoonHaptics.executorOverride = null;
      SukoonHaptics.delayOverride = (Duration d) => Future<void>.delayed(d);
      SukoonHaptics.enabled = true;
    });

    test('pattern beats fire in order with their delays', () async {
      final List<SukoonHapticKind> kinds = <SukoonHapticKind>[];
      final List<Duration> delays = <Duration>[];
      SukoonHaptics.executorOverride = (SukoonHapticKind k) async {
        kinds.add(k);
      };
      SukoonHaptics.delayOverride = (Duration d) async {
        delays.add(d);
      };

      await SukoonHaptics.play(SukoonHapticPattern.success);
      expect(kinds, <SukoonHapticKind>[
        SukoonHapticKind.light,
        SukoonHapticKind.medium,
      ]);
      expect(delays, <Duration>[const Duration(milliseconds: 90)]);

      kinds.clear();
      delays.clear();
      await SukoonHaptics.play(SukoonHapticPattern.heartbeat);
      expect(kinds.length, 4);
      expect(
        SukoonHapticPattern.heartbeat.duration,
        const Duration(milliseconds: 1000),
      );
    });

    test('disabled haptics stay silent', () async {
      int calls = 0;
      SukoonHaptics.executorOverride = (_) async => calls++;
      SukoonHaptics.enabled = false;
      await SukoonHaptics.play(SukoonHapticPattern.error);
      expect(calls, 0);
    });
  });

  group('SukoonSoundComposer', () {
    final List<MethodCall> calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('sukoon_ui/sounds'), (
            MethodCall call,
          ) async {
            calls.add(call);
            return null;
          });
      SukoonSoundComposer.delayOverride = (_) async {};
      SukoonSounds.instance.enabled = true;
      SukoonSounds.instance.volume = 0.5;
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('sukoon_ui/sounds'),
            null,
          );
      SukoonSoundComposer.delayOverride = (Duration d) =>
          Future<void>.delayed(d);
      SukoonSounds.instance.enabled = false;
      SukoonSounds.instance.volume = 0.55;
    });

    test('chain plays cues in order over the sounds channel', () async {
      await SukoonSoundComposer.chain(SukoonSoundComposer.levelUpSequence);
      expect(calls.length, 2);
      expect(calls[0].method, 'play');
      expect((calls[0].arguments as Map<dynamic, dynamic>)['name'], 'coin');
      expect((calls[1].arguments as Map<dynamic, dynamic>)['name'], 'level_up');
      expect((calls[0].arguments as Map<dynamic, dynamic>)['volume'], 0.5);
    });

    test('asset names match the bundled WAV files', () {
      expect(
        SukoonSoundPackV2.values.map((SukoonSoundPackV2 s) => s.assetName),
        containsAll(<String>[
          'island_pop',
          'shutter',
          'coin',
          'level_up',
          'heartbeat',
        ]),
      );
      for (final SukoonSoundPackV2 s in SukoonSoundPackV2.values) {
        expect(
          File('assets/sounds/${s.assetName}.wav').existsSync(),
          isTrue,
          reason: '${s.assetName}.wav should be bundled',
        );
      }
    });

    test('disabled master switch silences the composer', () async {
      SukoonSounds.instance.enabled = false;
      await SukoonSoundComposer.chain(SukoonSoundComposer.islandSequence);
      expect(calls, isEmpty);
    });
  });

  test(
    'CLI generator writes a valid login screen, refuses overwrite',
    () async {
      final String? dart = _findDart();
      if (dart == null) {
        markTestSkipped('dart executable not found');
        return;
      }
      final Directory tmp = await Directory.systemTemp.createTemp(
        'sukoon_gen_test',
      );
      addTearDown(() => tmp.delete(recursive: true));
      final String out = '${tmp.path}/login_screen.dart';

      final ProcessResult result = await Process.run(dart, <String>[
        'run',
        'tool/sukoon_gen.dart',
        'login',
        out,
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      final String code = await File(out).readAsString();
      expect(code, contains("import 'package:sukoon_ui/sukoon_ui.dart';"));
      expect(code, contains('class LoginScreen'));

      final ProcessResult again = await Process.run(dart, <String>[
        'run',
        'tool/sukoon_gen.dart',
        'login',
        out,
      ]);
      expect(again.exitCode, isNot(0)); // refuses overwrite without --force

      final ProcessResult bad = await Process.run(dart, <String>[
        'run',
        'tool/sukoon_gen.dart',
        'nope',
      ]);
      expect(bad.exitCode, isNot(0));
      expect('${bad.stderr}', contains('Usage'));
    },
  );
}

/// Locate a `dart` executable: FLUTTER_ROOT, PATH, or by walking up
/// from the flutter_tester binary to the SDK's bundled Dart.
String? _findDart() {
  final List<String> candidates = <String>[];
  final String? flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    candidates.add('$flutterRoot/bin/cache/dart-sdk/bin/dart');
    candidates.add('$flutterRoot/bin/dart');
  }
  Directory dir = File(Platform.resolvedExecutable).parent;
  for (int i = 0; i < 8; i++) {
    candidates.add('${dir.path}/cache/dart-sdk/bin/dart');
    candidates.add('${dir.path}/dart-sdk/bin/dart');
    dir = dir.parent;
  }
  for (final String candidate in candidates) {
    if (File(candidate).existsSync()) return candidate;
  }
  return 'dart'; // last resort: PATH lookup by Process.run
}
