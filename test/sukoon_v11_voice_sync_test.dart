// Sukoon UI v11 — voice/a11y pro + offline/sync engine tests.
// Imports the new libraries directly (coordinator wires the exports).

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonLuxury.calmLight(),
    darkTheme: SukoonLuxury.agentDark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Timed pumps: orb/island animations repeat by design.
Future<void> _pump(WidgetTester tester, [int ms = 500]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: ms));
}

void main() {
  group('SukoonVoiceMatcher (Arabic intents)', () {
    final SukoonVoiceMatcher matcher = SukoonVoiceMatcher.arabicDefaults();

    test('normalizes diacritics, hamza, ة/ه, ى/ي, tatweel', () {
      expect(
        SukoonVoiceMatcher.normalizeArabic('شغِّل الموسيقىٰ'),
        'شغل الموسيقي',
      );
      expect(SukoonVoiceMatcher.normalizeArabic('الإعدادات'), 'الاعدادات');
      expect(SukoonVoiceMatcher.normalizeArabic('مــرحبا؟'), 'مرحبا');
    });

    test('matches Arabic intents inside longer utterances', () {
      expect(matcher.match('شغّل الموسيقى')?.command.id, 'play');
      expect(matcher.match('افتح الاعدادات')?.command.id, 'open_settings');
      expect(matcher.match('وديني المطار')?.command.id, 'navigate');
      expect(matcher.match('ذكرني بالاجتماع بكره')?.command.id, 'reminder');
      expect(matcher.match('علّي الصوت شوية')?.command.id, 'volume_up');
      expect(matcher.match('وطي الصوت')?.command.id, 'volume_down');
      expect(matcher.match('شغل الوضع الليلي')?.command.id, 'dark_mode');
      expect(matcher.match('ارجع')?.command.id, 'back');
    });

    test('exact phrase scores 1.0; unknown speech returns null', () {
      expect(matcher.match('تمام')?.confidence, 1);
      expect(matcher.match('الجو حلو النهارده'), isNull);
      expect(matcher.match(''), isNull);
    });

    test('matchAll ranks best first with confidence', () {
      final List<SukoonVoiceMatch> all = matcher.matchAll('ابعت رسالة لسارة');
      expect(all.first.command.id, 'message');
      expect(all.first.confidence, greaterThan(0.7));
      expect(all.first.confidencePercent, greaterThan(70));
    });

    test('custom commands + threshold', () {
      const SukoonVoiceMatcher custom = SukoonVoiceMatcher(<SukoonVoiceCommand>[
        SukoonVoiceCommand(
          id: 'coffee',
          title: 'قهوة',
          phrases: <String>['اعمل قهوة'],
        ),
      ], threshold: 0.9);
      expect(custom.match('اعمل قهوة')?.command.id, 'coffee');
      expect(custom.match('قهوة'), isNull); // below strict threshold
    });
  });

  group('SukoonVoiceOrb + command sheet', () {
    testWidgets('orb renders every state with Arabic label', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      for (final SukoonVoiceState state in SukoonVoiceState.values) {
        await tester.pumpWidget(
          _wrap(SukoonVoiceOrb(state: state, level: 0.6)),
        );
        await _pump(tester, 400);
        expect(find.byType(SukoonVoiceOrb), findsOneWidget);
        expect(find.text(state.labelAr), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('orb tap fires callback', (WidgetTester tester) async {
      _phone(tester);
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          SukoonVoiceOrb(state: SukoonVoiceState.idle, onTap: () => taps++),
        ),
      );
      await _pump(tester);
      await tester.tap(find.byType(SukoonVoiceOrb));
      expect(taps, 1);
    });

    testWidgets('sheet reveals transcript, highlights match, confirms', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonVoiceMatch? chosen;
      await tester.pumpWidget(
        _wrap(
          SukoonVoiceCommandSheet(
            transcript: 'شغل الموسيقى',
            onCommandChosen: (SukoonVoiceMatch m) => chosen = m,
          ),
        ),
      );
      await _pump(tester, 700); // word reveal: 2 words × 160ms
      expect(find.text('شغل'), findsOneWidget);
      expect(find.text('الموسيقى'), findsOneWidget);
      expect(find.textContaining('الثقة'), findsOneWidget);
      await tester.tap(find.text('تنفيذ'));
      await _pump(tester, 200);
      expect(chosen?.command.id, 'play');
      expect(tester.takeException(), isNull);
    });

    testWidgets('sheet chip chooses command with full confidence', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonVoiceMatch? chosen;
      await tester.pumpWidget(
        _wrap(
          SukoonVoiceCommandSheet(
            transcript: '',
            state: SukoonVoiceState.idle,
            onCommandChosen: (SukoonVoiceMatch m) => chosen = m,
          ),
        ),
      );
      await _pump(tester);
      await tester.tap(find.text('بحث').first);
      await _pump(tester, 200);
      expect(chosen?.command.id, 'search');
      expect(chosen?.confidence, 1);
    });
  });

  group('announcer, focus visualizer, readable, reachability', () {
    testWidgets('announcer shows visual toast mirror and clears', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      late BuildContext captured;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (BuildContext context) {
              captured = context;
              return const SizedBox(height: 100);
            },
          ),
        ),
      );
      await _pump(tester);
      await SukoonAnnouncer.announce(
        captured,
        'تم حفظ التغييرات',
        showToast: true,
        toastDuration: const Duration(seconds: 2),
      );
      await _pump(tester, 400);
      expect(find.byType(SukoonAnnouncementToast), findsOneWidget);
      expect(find.text('تم حفظ التغييرات'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(SukoonAnnouncementToast), findsNothing);
    });

    testWidgets('focus order visualizer overlays numbered rects', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            height: 220,
            child: SukoonFocusOrderVisualizer(
              rects: <SukoonFocusRect>[
                SukoonFocusRect(
                  rect: Rect.fromLTWH(16, 16, 120, 48),
                  label: 'بحث',
                ),
                SukoonFocusRect(
                  rect: Rect.fromLTWH(16, 80, 120, 48),
                  label: 'حفظ',
                ),
              ],
              child: ColoredBox(color: Color(0xFFEEEEEE)),
            ),
          ),
        ),
      );
      await _pump(tester);
      expect(find.byType(SukoonFocusOrderVisualizer), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('readable preset applies spacing and scale', () {
      const TextStyle base = TextStyle(fontSize: 16, letterSpacing: 0.2);
      final TextStyle styled = SukoonReadablePreset.dyslexiaFriendly.applyTo(
        base,
      );
      expect(styled.letterSpacing, closeTo(1.1, 0.001));
      expect(styled.wordSpacing, 3.2);
      expect(styled.height, 1.9);
      expect(styled.fontSize, closeTo(17.28, 0.001));
      expect(SukoonReadablePreset.standard.isEnhanced, isFalse);
      expect(SukoonLargeTargetMode.minSize(true), 64);
      expect(SukoonLargeTargetMode.extraPadding(true, 40), 12);
    });

    testWidgets('readable toggle tile reports change', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      bool? value;
      await tester.pumpWidget(
        _wrap(
          SukoonReadableToggleTile(
            enabled: false,
            onChanged: (bool v) => value = v,
          ),
        ),
      );
      await _pump(tester);
      expect(find.text('قراءة مريحة'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('تبديل القراءة المريحة'));
      await _pump(tester, 200);
      expect(value, isTrue);
    });

    testWidgets('reachability handle toggles shift', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      bool? shifted;
      await tester.pumpWidget(
        MaterialApp(
          theme: SukoonLuxury.calmLight(),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: SukoonReachabilityV2(
              onShiftedChanged: (bool v) => shifted = v,
              child: const ColoredBox(
                color: Color(0xFFF5F2EB),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      await _pump(tester);
      await tester.tap(find.text('يد واحدة'));
      await _pump(tester, 600);
      expect(shifted, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('SukoonHapticRhythm + composer', () {
    test('addBeat keeps order and de-duplicates near beats', () {
      final SukoonHapticRhythm pattern = SukoonHapticRhythm.empty
          .addBeat(const SukoonHapticRhythmBeat(offsetMs: 300))
          .addBeat(
            const SukoonHapticRhythmBeat(
              offsetMs: 0,
              strength: SukoonHapticStrength.heavy,
            ),
          )
          .addBeat(const SukoonHapticRhythmBeat(offsetMs: 10)); // dup of 0ms
      expect(pattern.beatCount, 2);
      expect(pattern.beats.first.offsetMs, 0);
      expect(pattern.beats.first.strength, SukoonHapticStrength.heavy);
      expect(pattern.durationMs, 300 + 55);
    });

    test('export list is [wait, vibrate, ...] and round-trips', () {
      final SukoonHapticRhythm pattern = SukoonHapticRhythm.empty
          .addBeat(const SukoonHapticRhythmBeat(offsetMs: 0))
          .addBeat(
            const SukoonHapticRhythmBeat(
              offsetMs: 300,
              strength: SukoonHapticStrength.heavy,
            ),
          );
      expect(pattern.toExportList(), <int>[0, 55, 245, 110]);
      final SukoonHapticRhythm back = SukoonHapticRhythm.fromExportList(
        pattern.toExportList(),
      );
      expect(back.beatCount, 2);
      expect(back.beats.last.strength, SukoonHapticStrength.heavy);
    });

    test('quantize snaps to grid; presets are non-empty', () {
      final SukoonHapticRhythm snapped = SukoonHapticRhythm.fromBeats(
        const <SukoonHapticRhythmBeat>[
          SukoonHapticRhythmBeat(offsetMs: 130),
          SukoonHapticRhythmBeat(offsetMs: 470),
        ],
      ).quantized(stepMs: 100);
      expect(
        snapped.beats.map((SukoonHapticRhythmBeat b) => b.offsetMs).toList(),
        <int>[100, 500],
      );
      expect(SukoonHapticRhythm.heartbeat.beatCount, 4);
      expect(SukoonHapticRhythm.success.removeLast().beatCount, 2);
    });

    testWidgets('composer pads add beats; play uses injected player', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<SukoonHapticRhythmBeat> played = <SukoonHapticRhythmBeat>[];
      SukoonHapticRhythm? latest;
      await tester.pumpWidget(
        _wrap(
          SukoonHapticRhythmComposer(
            beatPlayer: played.add,
            onPatternChanged: (SukoonHapticRhythm p) => latest = p,
          ),
        ),
      );
      await _pump(tester);
      await tester.tap(find.text('قوية'));
      await _pump(tester, 120);
      await tester.tap(find.text('خفيفة'));
      await _pump(tester, 120);
      expect(latest?.beatCount, greaterThanOrEqualTo(1));
      expect(played, isNotEmpty);
      await tester.tap(find.text('تشغيل'));
      await _pump(tester, 300);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('sync models + queue controller', () {
    SukoonSyncItem item(
      String id, {
      SukoonSyncItemStatus status = SukoonSyncItemStatus.queued,
      double progress = 0,
    }) {
      return SukoonSyncItem(
        id: id,
        title: 'عنصر $id',
        status: status,
        progress: progress,
        updatedAt: DateTime(2026, 12, 24, 12),
      );
    }

    test('item transitions: retry, progress→done, fail, conflict', () {
      final SukoonSyncItem failed = item('a').markFailed('انقطع الاتصال');
      expect(failed.status, SukoonSyncItemStatus.failed);
      expect(failed.errorMessage, 'انقطع الاتصال');
      final SukoonSyncItem retried = failed.retry();
      expect(retried.status, SukoonSyncItemStatus.queued);
      expect(retried.progress, 0);
      expect(retried.errorMessage, isNull);
      expect(retried.withProgress(0.5).status, SukoonSyncItemStatus.syncing);
      expect(retried.withProgress(1).status, SukoonSyncItemStatus.done);
      expect(retried.markConflict().needsAttention, isTrue);
    });

    test('controller retry/cancel/pause/progress/aggregate', () {
      final SukoonSyncQueueController queue = SukoonSyncQueueController(
        items: <SukoonSyncItem>[
          item('a', status: SukoonSyncItemStatus.failed),
          item('b', status: SukoonSyncItemStatus.syncing, progress: 0.5),
          item('c'),
        ],
      );
      expect(queue.aggregateStatus, SukoonSyncItemStatus.failed);
      expect(queue.overallProgress, closeTo(0.5 / 3, 0.001));

      queue.retry('a');
      expect(queue.byId('a')?.status, SukoonSyncItemStatus.queued);
      expect(queue.aggregateStatus, SukoonSyncItemStatus.syncing);

      queue.setProgress('b', 1);
      expect(queue.byId('b')?.status, SukoonSyncItemStatus.done);
      expect(queue.doneCount, 1);

      queue.pauseAll();
      expect(queue.paused, isTrue);
      queue.resumeAll();
      expect(queue.paused, isFalse);

      queue.cancel('c');
      expect(queue.byId('c'), isNull);
      queue.clearDone();
      expect(queue.totalCount, 1);
      queue.dispose();
    });

    testWidgets('queue manager retry tap + pause-all + empty state', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonSyncQueueController queue = SukoonSyncQueueController(
        items: <SukoonSyncItem>[
          SukoonSyncItem(
            id: 'doc',
            title: 'خطة الأسبوع',
            kind: SukoonSyncKind.document,
            status: SukoonSyncItemStatus.failed,
            errorMessage: 'انقطع الاتصال',
            updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
          SukoonSyncItem(
            id: 'img',
            title: 'صورة الغلاف',
            kind: SukoonSyncKind.image,
            status: SukoonSyncItemStatus.syncing,
            progress: 0.4,
            updatedAt: DateTime.now(),
          ),
        ],
      );
      addTearDown(queue.dispose);
      await tester.pumpWidget(_wrap(SukoonSyncQueueManager(controller: queue)));
      await _pump(tester);
      expect(find.text('خطة الأسبوع'), findsOneWidget);
      expect(find.text('انقطع الاتصال'), findsOneWidget);

      await tester.tap(find.text('إيقاف الكل'));
      await _pump(tester, 200);
      expect(queue.paused, isTrue);
      await tester.tap(find.text('استئناف الكل'));
      await _pump(tester, 200);
      expect(queue.paused, isFalse);

      await tester.tap(find.text('إعادة المحاولة'));
      await _pump(tester, 200);
      expect(queue.byId('doc')?.status, SukoonSyncItemStatus.queued);

      queue.setItems(const <SukoonSyncItem>[]);
      await _pump(tester, 200);
      expect(find.text('كل شيء محدّث'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('conflict merge', () {
    final List<SukoonConflictField> fields = <SukoonConflictField>[
      const SukoonConflictField(
        key: 'title',
        label: 'العنوان',
        mineValue: 'خطتي',
        theirsValue: 'خطة الفريق',
      ),
      SukoonConflictField(
        key: 'note',
        label: 'ملاحظة',
        mineValue: 'قديمة',
        theirsValue: 'جديدة',
        mineUpdatedAt: DateTime(2026, 12, 24, 10),
        theirsUpdatedAt: DateTime(2026, 12, 24, 12),
      ),
      const SukoonConflictField(
        key: 'tag',
        label: 'وسم',
        mineValue: 'عمل',
        theirsValue: 'عمل',
      ),
    ];

    test('merge honors per-field choices and defaults', () {
      final Map<String, String> merged = SukoonConflictMerger.merge(
        fields,
        const <String, SukoonConflictChoice>{
          'title': SukoonConflictChoice.mine,
          'note': SukoonConflictChoice.theirs,
        },
      );
      expect(merged['title'], 'خطتي');
      expect(merged['note'], 'جديدة');
      expect(merged['tag'], 'عمل');
    });

    test('suggestChoices picks newer side, identical keeps mine', () {
      final Map<String, SukoonConflictChoice> suggested =
          SukoonConflictMerger.suggestChoices(fields);
      expect(suggested['note'], SukoonConflictChoice.theirs);
      expect(suggested['tag'], SukoonConflictChoice.mine);
    });

    testWidgets('conflict sheet field pick + merge callback', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonConflictResolution? resolution;
      await tester.pumpWidget(
        _wrap(
          SukoonConflictSheet(
            fields: fields,
            itemId: 'doc',
            onResolved: (SukoonConflictResolution r) => resolution = r,
          ),
        ),
      );
      await _pump(tester);
      expect(find.text('نسختي'), findsWidgets);
      expect(find.text('نسختهم'), findsWidgets);
      // Pick theirs for the title, keep suggested (theirs) for note.
      await tester.tap(find.text('خطة الفريق'));
      await _pump(tester, 200);
      await tester.tap(find.text('دمج وحفظ'));
      await _pump(tester, 200);
      expect(resolution?.itemId, 'doc');
      expect(resolution?.values['title'], 'خطة الفريق');
      expect(resolution?.values['note'], 'جديدة');
      expect(tester.takeException(), isNull);
    });
  });

  group('storage + backup + island pill', () {
    test('byte formatting in Arabic units', () {
      expect(SukoonSyncFormat.bytes(0), '0 بايت');
      expect(SukoonSyncFormat.bytes(512), '512 بايت');
      expect(SukoonSyncFormat.bytes(1536), '1.5 كيلوبايت');
      expect(SukoonSyncFormat.bytes(5 * 1024 * 1024), '5.0 ميجابايت');
      expect(SukoonSyncFormat.bytes(2 * 1024 * 1024 * 1024), '2.0 جيجابايت');
      expect(SukoonSyncFormat.bytes(2048, arabicUnits: false), '2.0 KB');
      expect(SukoonSyncFormat.bytes(-10), '0 بايت');
    });

    test('Arabic relative time + percent', () {
      final DateTime now = DateTime(2026, 12, 24, 12);
      expect(SukoonSyncFormat.relativeTimeArabic(now, now: now), 'الآن');
      expect(
        SukoonSyncFormat.relativeTimeArabic(
          now.subtract(const Duration(minutes: 5)),
          now: now,
        ),
        'قبل 5 دقائق',
      );
      expect(
        SukoonSyncFormat.relativeTimeArabic(
          now.subtract(const Duration(hours: 2)),
          now: now,
        ),
        'قبل ساعتين',
      );
      expect(
        SukoonSyncFormat.relativeTimeArabic(
          now.subtract(const Duration(days: 1)),
          now: now,
        ),
        'أمس',
      );
      expect(SukoonSyncFormat.percent(0.756), '76٪');
    });

    testWidgets('storage manager clear requires inline confirm', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonStorageCategory? cleared;
      await tester.pumpWidget(
        _wrap(
          SukoonStorageManager(
            totalCapacityBytes: 1024 * 1024 * 1024,
            categories: const <SukoonStorageCategory>[
              SukoonStorageCategory(
                id: 'cache',
                label: 'ذاكرة مؤقتة',
                bytes: 300 * 1024 * 1024,
                icon: Icons.cached_rounded,
                clearable: true,
              ),
              SukoonStorageCategory(
                id: 'docs',
                label: 'مستندات',
                bytes: 100 * 1024 * 1024,
                icon: Icons.description_rounded,
              ),
            ],
            onClear: (SukoonStorageCategory c) => cleared = c,
          ),
        ),
      );
      await _pump(tester);
      expect(find.textContaining('ميجابايت'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('مسح ذاكرة مؤقتة'));
      await _pump(tester, 200);
      expect(cleared, isNull); // not yet confirmed
      await tester.tap(find.text('مسح'));
      await _pump(tester, 200);
      expect(cleared?.id, 'cache');
      expect(tester.takeException(), isNull);
    });

    testWidgets('backup card progress + restore confirm', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonRestorePoint? restored;
      bool backupTapped = false;
      await tester.pumpWidget(
        _wrap(
          SukoonBackupCard(
            lastBackupAt: DateTime.now().subtract(const Duration(hours: 3)),
            lastBackupSizeBytes: 40 * 1024 * 1024,
            onBackupNow: () => backupTapped = true,
            restorePoints: <SukoonRestorePoint>[
              SukoonRestorePoint(
                id: 'r1',
                label: 'قبل التحديث',
                createdAt: DateTime.now().subtract(const Duration(days: 2)),
                sizeBytes: 38 * 1024 * 1024,
              ),
            ],
            onRestore: (SukoonRestorePoint p) => restored = p,
          ),
        ),
      );
      await _pump(tester);
      expect(find.textContaining('آخر نسخة'), findsOneWidget);
      await tester.tap(find.text('نسخ احتياطي الآن'));
      await _pump(tester, 200);
      expect(backupTapped, isTrue);
      await tester.tap(find.text('استعادة'));
      await _pump(tester, 200);
      expect(restored, isNull);
      await tester.tap(find.text('تأكيد'));
      await _pump(tester, 200);
      expect(restored?.id, 'r1');
      expect(tester.takeException(), isNull);
    });

    testWidgets('island pill renders states + count badge', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      for (final SukoonIslandSyncState state in SukoonIslandSyncState.values) {
        await tester.pumpWidget(
          _wrap(SukoonSyncIslandPill(state: state, progress: 0.5, count: 3)),
        );
        await _pump(tester, 400);
        expect(find.text(state.labelAr), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
