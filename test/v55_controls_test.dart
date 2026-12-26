import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v55 controls gen 16 — pure six-room transition (all /
// some / none together, pending, done, midnight wrap, instant,
// empty, abbreviated room labels), self-describing bundle (Arabic
// README + Arabic CHANGELOG + CSV + Markdown + manifest agreeing,
// shares summing to ١٠٠٠٠, deterministic, sanitized base name,
// throws, verify catches a tampered/missing README or CHANGELOG),
// per-room merge learner (separate confidence/history per room,
// one room never teaches another, tie teaches nothing) and
// per-room learned merge (≥٦٠٠‰ in that room decides with a
// reason naming the room, below it auto rules, manual always
// wins), six-room island widget (six rows, tap names the room,
// ٩٢٪, no overflow), bundle sheet (README + CHANGELOG previews,
// one host call, confirm/cancel draft), merge-learn-per-room
// sheet (learned reason names room, chip override records into
// that room only on confirm, cancel teaches nothing, defaults
// never teach), undo swipe ١–٨ compact stages with abbreviated
// labels + cancel + redo + cap + LTR + keyboard, audit.

Widget _app(Widget child, {double width = 350, bool rtl = true}) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (BuildContext context, Widget? built) {
      return Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: built!,
      );
    },
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

void _big(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Six rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥); the
/// sixth has a long name to exercise abbreviation.
List<SukoonRoomSceneV55> _rooms() => const <SukoonRoomSceneV55>[
  SukoonRoomSceneV55(
    name: 'المعيشة',
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 24,
    startMinute: 420,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV55(
    name: 'النوم',
    fromScene: 'نوم',
    toScene: 'قراءة',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 450,
    durationMinutes: 30,
  ),
  SukoonRoomSceneV55(
    name: 'المكتب',
    fromScene: 'هدوء',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 440,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV55(
    name: 'المطبخ',
    fromScene: 'صباح',
    toScene: 'طبخ',
    fromTemp: 21,
    toTemp: 25,
    startMinute: 400,
    durationMinutes: 120,
  ),
  SukoonRoomSceneV55(
    name: 'الأطفال',
    fromScene: 'لعب',
    toScene: 'مذاكرة',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 435,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV55(
    name: 'غرفة الضيوف الكبيرة',
    fromScene: 'هدوء',
    toScene: 'استقبال',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 430,
    durationMinutes: 70,
  ),
];

List<SukoonPeriodDataV49> _periods() => const <SukoonPeriodDataV49>[
  SukoonPeriodDataV49(label: 'الحالية', values: <double>[10, 20, 50, 80, 90]),
  SukoonPeriodDataV49(label: 'السابقة', values: <double>[30, 40]),
  SukoonPeriodDataV49(label: 'قبلها', values: <double>[60]),
  SukoonPeriodDataV49(label: 'الأقدم', values: <double>[]),
];

/// source: صباحًا ٧ on/٢٢ (conflict), مساءً ١٩:٣٠ off/٢٠
/// (identical), رياضة ٦ on/٢١ (added). target: صباحًا ٧ off/٢٠,
/// مساءً off/٢٠, نوم ٢٣ on/١٩ (kept).
List<SukoonScheduleSlotV55> _source() => const <SukoonScheduleSlotV55>[
  SukoonScheduleSlotV55(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV55(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV55(label: 'رياضة', minute: 360, enabled: true, temp: 21),
];

List<SukoonScheduleSlotV55> _target() => const <SukoonScheduleSlotV55>[
  SukoonScheduleSlotV55(label: 'صباحًا', minute: 420, enabled: false, temp: 20),
  SukoonScheduleSlotV55(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV55(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];

/// A learner taught «استخدام المصدر» for صباحًا three times IN
/// غرفة النوم only.
SukoonMergeLearnerPerRoomV55 _taughtLearner() {
  final SukoonMergeLearnerPerRoomV55 learner = SukoonMergeLearnerPerRoomV55();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      resolution: SukoonConflictResolutionV55.useSource,
    );
  }
  return learner;
}

void main() {
  group('sukoonSixRoomTransitionV55 pure', () {
    test('all six transitioning together at ٧:٤٥', () {
      final SukoonSixRoomTransitionV55 r = sukoonSixRoomTransitionV55(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(6));
      expect(r.allTogether, isTrue);
      expect(r.allTransitioning, isTrue);
      expect(r.transitioningCount, 6);
      expect(r.summary, 'الغرف الست تنتقل الآن معًا');
      expect(r.states[0].progress, 0.75);
      expect(r.states[0].currentTemp, 23);
      expect(r.states[1].progress, 0.5);
      expect(r.states[1].currentTemp, 20.5);
      expect(r.states[5].inTransition, isTrue);
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonSixRoomTransitionV55 early = sukoonSixRoomTransitionV55(
        rooms: _rooms(),
        nowMinute: 410,
      );
      expect(early.allTogether, isFalse);
      expect(early.anyTransitioning, isTrue);
      expect(early.summary, contains('المطبخ'));
      final SukoonSixRoomTransitionV55 before = sukoonSixRoomTransitionV55(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(before.anyTransitioning, isFalse);
      expect(before.summary, contains('لا انتقال الآن'));
      final SukoonSixRoomTransitionV55 after = sukoonSixRoomTransitionV55(
        rooms: _rooms(),
        nowMinute: 600,
      );
      expect(after.summary, 'اكتمل انتقال كل الغرف');
      expect(after.averageProgress, 1);
    });

    test('midnight wrap, instant switch, empty', () {
      final SukoonSixRoomTransitionV55 night = sukoonSixRoomTransitionV55(
        rooms: const <SukoonRoomSceneV55>[
          SukoonRoomSceneV55(
            name: 'النوم',
            fromScene: 'سهر',
            toScene: 'نوم',
            fromTemp: 22,
            toTemp: 19,
            startMinute: 1410,
            durationMinutes: 60,
          ),
          SukoonRoomSceneV55(
            name: 'المكتب',
            fromScene: 'عمل',
            toScene: 'هدوء',
            fromTemp: 21,
            toTemp: 20,
            startMinute: 15,
            durationMinutes: 0,
          ),
        ],
        nowMinute: 15,
      );
      expect(night.states[0].inTransition, isTrue);
      expect(night.states[0].progress, 0.75);
      expect(night.states[1].inTransition, isFalse);
      expect(night.states[1].isDone, isTrue);
      final SukoonSixRoomTransitionV55 empty = sukoonSixRoomTransitionV55(
        rooms: const <SukoonRoomSceneV55>[],
        nowMinute: 0,
      );
      expect(empty.summary, 'لا غرف بعد');
      expect(empty.allTogether, isFalse);
    });

    test('room labels abbreviate without losing short names', () {
      expect(sukoonAbbreviateRoomLabelV55('المعيشة'), 'المعيشة');
      expect(sukoonAbbreviateRoomLabelV55('غرفة الضيوف الكبيرة'), 'الضيوف…');
      expect(
        sukoonAbbreviateRoomLabelV55('غرفة الضيوف الكبيرة').runes.length,
        lessThanOrEqualTo(9),
      );
      final SukoonSixRoomTransitionV55 r = sukoonSixRoomTransitionV55(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states[5].line, contains('غرفة الضيوف الكبيرة'));
      expect(r.states[5].shortLine, startsWith('الضيوف…:'));
    });
  });

  group('SukoonSixRoomLiveIslandV55 widget', () {
    testWidgets('six rows in one ٩٢٪ island; tap names the room', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonSixRoomLiveIslandV55(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف الست تنتقل الآن معًا'), findsOneWidget);
      for (int i = 0; i < 6; i++) {
        expect(
          find.byKey(ValueKey<String>('six-room-row-v55-$i')),
          findsOneWidget,
        );
        expect(
          tester
              .getSize(find.byKey(ValueKey<String>('six-room-row-v55-$i')))
              .height,
          greaterThanOrEqualTo(48),
        );
      }
      // Abbreviated long name on the row; full name named on tap.
      expect(find.textContaining('الضيوف…:'), findsOneWidget);
      expect(find.text('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('six-room-island-v55')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('six-room-row-v55-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(find.text('المحددة: غرفة الضيوف الكبيرة'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 5]);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonSixRoomLiveIslandV55(
            rooms: _rooms(),
            nowMinute: 300,
            dark: true,
          ),
          width: 390,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('يبدأ بعد'), findsWidgets);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('six-room-island-v55')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleReadmeChangelogV55 pure', () {
    SukoonExportBundleReadmeChangelogV55 bundle() =>
        sukoonCompareBundleReadmeChangelogV55(
          title: 'مقارنة الاستهلاك',
          periods: _periods(),
          rangeStart: 20,
          rangeEnd: 80,
          unit: 'واط',
          changelogEntries: const <String>['أضيف سجل التغييرات إلى الحزمة'],
        );

    test('README + CHANGELOG first, then data + manifest agree', () {
      final SukoonExportBundleReadmeChangelogV55 b = bundle();
      expect(b.files, hasLength(5));
      expect(b.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'sukoon-compare.csv',
        'sukoon-compare.md',
        'manifest.json',
      ]);
      expect(b.readme.content, contains('CHANGELOG.md'));
      expect(b.readme.content, contains('FNV-1a'));
      expect(b.readme.content, contains('ليست توقيعًا'));
      expect(b.changelog.content, contains('# سجل التغييرات'));
      expect(b.changelog.content, contains('الإصدار ٥٥٫٠٫٠'));
      expect(b.changelog.content, contains('أضيف سجل التغييرات إلى الحزمة'));
      expect(b.changelog.content, contains('الحالية'));
      expect(b.csv.mime, 'text/csv');
      expect(b.markdown.name, 'sukoon-compare.md');
      final Map<String, Object?> manifest =
          jsonDecode(b.manifestJson) as Map<String, Object?>;
      expect(manifest['schema'], 'sukoon.compare-bundle/55');
      expect(manifest['readme'], 'README.md');
      expect(manifest['changelog'], 'CHANGELOG.md');
      expect(manifest['shareBasisPointsTotal'], 10000);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(5));
      for (final Object? entry in files) {
        final Map<String, Object?> e = entry! as Map<String, Object?>;
        if (e['self'] == true) continue;
        final SukoonBundleFileV55 f = b.files.firstWhere(
          (SukoonBundleFileV55 x) => x.name == e['name'],
        );
        expect(e['bytes'], sukoonBundleBytesV55(f.content));
        expect(e['checksum'], sukoonBundleChecksumV55(f.content));
      }
      expect(sukoonVerifyBundleManifestV55(b), isEmpty);
    });

    test('verify catches tampered or missing README and CHANGELOG', () {
      final SukoonExportBundleReadmeChangelogV55 b = bundle();
      SukoonExportBundleReadmeChangelogV55 tamper(String name) =>
          SukoonExportBundleReadmeChangelogV55(
            files: <SukoonBundleFileV55>[
              for (final SukoonBundleFileV55 f in b.files)
                f.name == name ? f.copyWith(content: '${f.content}عبث') : f,
            ],
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV55(tamper('README.md')),
        contains('بصمة مختلفة: README.md'),
      );
      expect(
        sukoonVerifyBundleManifestV55(tamper('CHANGELOG.md')),
        contains('بصمة مختلفة: CHANGELOG.md'),
      );
      final SukoonExportBundleReadmeChangelogV55 missingChangelog =
          SukoonExportBundleReadmeChangelogV55(
            files: b.files
                .where((SukoonBundleFileV55 f) => f.name != 'CHANGELOG.md')
                .toList(),
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV55(missingChangelog),
        contains('ملف مفقود: CHANGELOG.md'),
      );
      final SukoonExportBundleReadmeChangelogV55 missingReadme =
          SukoonExportBundleReadmeChangelogV55(
            files: b.files
                .where((SukoonBundleFileV55 f) => f.name != 'README.md')
                .toList(),
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV55(missingReadme),
        contains('ملف مفقود: README.md'),
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      final SukoonExportBundleReadmeChangelogV55 a = bundle();
      final SukoonExportBundleReadmeChangelogV55 b = bundle();
      expect(a, b);
      expect(a.manifestJson, b.manifestJson);
      final SukoonExportBundleReadmeChangelogV55 empty =
          sukoonCompareBundleReadmeChangelogV55(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV55(empty), isEmpty);
      expect(
        () => sukoonCompareBundleReadmeChangelogV55(
          title: ' ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: 'واط',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleReadmeChangelogV55(
          title: 'x',
          periods: _periods(),
          rangeStart: 5,
          rangeEnd: 1,
          unit: 'واط',
        ),
        throwsArgumentError,
      );
      final SukoonExportBundleReadmeChangelogV55 named =
          sukoonCompareBundleReadmeChangelogV55(
            title: 'مسماة',
            periods: _periods(),
            rangeStart: 0,
            rangeEnd: 100,
            unit: 'واط',
            baseName: 'a/b.csv',
          );
      expect(named.filenames, contains('a-b.csv'));
      expect(named.filenames, contains('a-b.md'));
    });
  });

  group('SukoonRangeCompareBundleReadmeChangelogV55 widget', () {
    testWidgets('sheet previews README+CHANGELOG, exports once', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleReadmeChangelogV55> exported =
          <SukoonExportBundleReadmeChangelogV55>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleReadmeChangelogV55(
            title: 'مقارنة الاستهلاك',
            periods: _periods(),
            min: 0,
            max: 100,
            unit: 'واط',
            onExport: exported.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v55')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v55')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/55'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v55')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-changelog-v55')),
        findsOneWidget,
      );
      expect(find.textContaining('سجل التغييرات'), findsWidgets);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v55')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v55')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v55')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(5));
      expect(exported.single.filenames.first, 'README.md');
      expect(exported.single.filenames[1], 'CHANGELOG.md');
      expect(sukoonVerifyBundleManifestV55(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v55')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v55')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v55')),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v55'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleReadmeChangelogV55(
            periods: _periods(),
            min: 0,
            max: 100,
            unit: 'واط',
            onExport: (_) {},
          ),
        ),
      );
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v55')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v55')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v55')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v55')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerPerRoomV55 pure', () {
    test('separate confidence and history per room', () {
      final SukoonMergeLearnerPerRoomV55 learner = _taughtLearner();
      learner.recordManualChoice(
        roomName: 'المعيشة',
        label: 'صباحًا',
        minute: 420,
        resolution: SukoonConflictResolutionV55.keepTarget,
      );
      expect(learner.learnedRooms, <String>['النوم', 'المعيشة']);
      expect(learner.totalChoices, 4);
      expect(learner.totalChoicesForRoom('النوم'), 3);
      expect(learner.totalChoicesForRoom('المعيشة'), 1);
      expect(learner.totalChoicesForRoom('المطبخ'), 0);
      expect(learner.useSourceCountForRoom('النوم'), 3);
      expect(learner.keepTargetCountForRoom('المعيشة'), 1);
      expect(
        learner.preferredResolutionForRoom('النوم'),
        SukoonConflictResolutionV55.useSource,
      );
      expect(
        learner.preferredResolutionForRoom('المعيشة'),
        SukoonConflictResolutionV55.keepTarget,
      );
      expect(learner.preferredResolutionForRoom('المطبخ'), isNull);
      expect(learner.confidencePermilleForRoom('النوم'), 1000);
      expect(learner.confidencePermilleForRoom('المطبخ'), 0);
      expect(learner.historyForRoom('النوم'), hasLength(3));
      expect(learner.historyForRoom('المعيشة'), hasLength(1));
      expect(learner.historyForRoom('المطبخ'), isEmpty);
      expect(learner.historyForRoom('النوم').first.line, contains('النوم'));
      expect(learner.explanationArForRoom('النوم'), contains('«النوم»'));
      expect(learner.explanationArForRoom('المطبخ'), contains('لم يتعلّم'));
      expect(learner.explanationAr, contains('النوم'));
      expect(learner.explanationAr, contains('المعيشة'));
    });

    test('a tie in one room teaches nothing there', () {
      final SukoonMergeLearnerPerRoomV55 learner =
          SukoonMergeLearnerPerRoomV55()
            ..recordManualChoice(
              roomName: 'النوم',
              label: 'صباحًا',
              minute: 420,
              resolution: SukoonConflictResolutionV55.useSource,
            )
            ..recordManualChoice(
              roomName: 'النوم',
              label: 'صباحًا',
              minute: 420,
              resolution: SukoonConflictResolutionV55.keepTarget,
            );
      expect(learner.preferredResolutionForRoom('النوم'), isNull);
      expect(learner.confidencePermilleForRoom('النوم'), 500);
      expect(learner.explanationArForRoom('النوم'), contains('تعادل'));
    });

    test('clearRoom forgets one room only', () {
      final SukoonMergeLearnerPerRoomV55 learner = _taughtLearner()
        ..recordManualChoice(
          roomName: 'المعيشة',
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV55.keepTarget,
        );
      learner.clearRoom('النوم');
      expect(learner.totalChoicesForRoom('النوم'), 0);
      expect(learner.totalChoicesForRoom('المعيشة'), 1);
      expect(learner.history, hasLength(1));
    });
  });

  group('sukoonScheduleMergeLearnPerRoomV55 pure', () {
    test('≥٦٠٠‰ in that room decides, reason names the room', () {
      final SukoonScheduleMergeLearnPerRoomResultV55 r =
          sukoonScheduleMergeLearnPerRoomV55(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
          );
      expect(r.roomName, 'النوم');
      expect(r.learnedCount, 1);
      expect(r.decisions, hasLength(1));
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV55.learnedPreference);
      expect(r.decisions.single.roomName, 'النوم');
      expect(r.decisions.single.reasonAr, contains('غرفة «النوم»'));
      expect(r.decisions.single.reasonAr, contains('١٠٠٠'));
      expect(r.decisions.single.conflict.roomName, 'النوم');
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.temp, 22);
    });

    test('another room\'s learning never decides here', () {
      // Taught in النوم, merging into المعيشة: no learned decision;
      // the announced auto rule (enabled wins) decides instead.
      final SukoonScheduleMergeLearnPerRoomResultV55 r =
          sukoonScheduleMergeLearnPerRoomV55(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
          );
      expect(r.learnedCount, 0);
      expect(r.autoCount, 1);
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV55.enabledWins);
    });

    test('below ٦٠٠‰ in that room the suggestion is not applied', () {
      final SukoonMergeLearnerPerRoomV55 learner =
          SukoonMergeLearnerPerRoomV55();
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'شغل',
          minute: 540,
          resolution: SukoonConflictResolutionV55.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV55.useSource,
        );
      }
      expect(learner.confidencePermilleForRoom('النوم'), 571);
      final SukoonScheduleMergeLearnPerRoomResultV55 r =
          sukoonScheduleMergeLearnPerRoomV55(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
          );
      expect(r.learnedCount, 0);
      expect(r.merged.first.temp, 22);
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomResultV55 r =
          sukoonScheduleMergeLearnPerRoomV55(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            resolutions: const <String, SukoonConflictResolutionV55>{
              'صباحًا': SukoonConflictResolutionV55.keepTarget,
            },
          );
      expect(r.manualCount, 1);
      expect(r.learnedCount, 0);
      expect(r.result.changedCount, 0);
      expect(r.merged.first.temp, 20);
      expect(r.decisions.single.reasonAr, contains('النوم'));
    });
  });

  group('SukoonRoomScheduleMergeLearnPerRoomV55 widget', () {
    testWidgets('sheet reason names room; override teaches that room', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerPerRoomV55 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomResultV55> applied =
          <SukoonScheduleMergeLearnPerRoomResultV55>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomV55(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            sourceRoomName: 'المعيشة',
            onApply: applied.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('سيحسم التعلّم ١'), findsOneWidget);
      expect(find.textContaining('«النوم»'), findsWidgets);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v55')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-sheet-v55')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-conflict-0-keep-v55'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-conflict-0-keep-v55')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(learner.keepTargetCountForRoom('النوم'), 0);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v55')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v55')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into النوم only.
      expect(learner.keepTargetCountForRoom('النوم'), 1);
      expect(learner.totalChoicesForRoom('النوم'), 4);
      expect(learner.totalChoicesForRoom('المعيشة'), 0);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerPerRoomV55 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomResultV55> applied =
          <SukoonScheduleMergeLearnPerRoomResultV55>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomV55(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v55')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-conflict-0-keep-v55')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-cancel-v55')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-cancel-v55')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoicesForRoom('النوم'), 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v55')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v55')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v55')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.learnedCount, 1);
      expect(learner.totalChoicesForRoom('النوم'), 3);
    });
  });

  group('SukoonUndoSwipePreview8V55 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
      SukoonUndoEntryV49(label: 'إعادة تسمية'),
      SukoonUndoEntryV49(label: 'ضغط أرشيف'),
      SukoonUndoEntryV49(label: 'أرشفة صور'),
      SukoonUndoEntryV49(label: 'تصدير نسخة'),
      SukoonUndoEntryV49(label: 'حفظ نسخة'),
    ];

    test('compact thresholds 48…384, offset capped, abbreviations', () {
      expect(SukoonUndoSwipePreview8V55.commitThreshold, 48);
      expect(SukoonUndoSwipePreview8V55.twoStepThreshold, 96);
      expect(SukoonUndoSwipePreview8V55.threeStepThreshold, 144);
      expect(SukoonUndoSwipePreview8V55.fourStepThreshold, 192);
      expect(SukoonUndoSwipePreview8V55.fiveStepThreshold, 240);
      expect(SukoonUndoSwipePreview8V55.sixStepThreshold, 288);
      expect(SukoonUndoSwipePreview8V55.sevenStepThreshold, 336);
      expect(SukoonUndoSwipePreview8V55.eightStepThreshold, 384);
      expect(SukoonUndoSwipePreview8V55.stageThresholds, hasLength(8));
      expect(SukoonUndoSwipePreview8V55.maxOffsetPx, lessThan(21));
      expect(sukoonAbbreviateActionLabelV55('إعادة تسمية'), 'تسمية');
      expect(sukoonAbbreviateActionLabelV55('حفظ نسخة'), 'حفظ');
      expect(sukoonAbbreviateActionLabelV55('حذف ٣ ملفات'), 'حذف');
      expect(sukoonAbbreviateActionLabelV55('حذف'), 'حذف');
    });

    testWidgets('preview ١→٨ abbreviated; release commits eight', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview8V55(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      expect(tester.takeException(), isNull);
      // Mini history rows are abbreviated too.
      expect(find.text('حفظ'), findsWidgets);
      expect(find.textContaining('آخر إجراء: حفظ نسخة'), findsOneWidget);

      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview8-v55')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-60, 0)); // past ٤٨
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ١١٠ > ٩٦
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: حفظ، تصدير'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ١٦٠
      await tester.pump();
      expect(find.textContaining('التراجع ٣ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٢١٠
      await tester.pump();
      expect(find.textContaining('التراجع ٤ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٢٦٠
      await tester.pump();
      expect(find.textContaining('التراجع ٥ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٣١٠
      await tester.pump();
      expect(find.textContaining('التراجع ٦ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٣٦٠ > ٣٣٦
      await tester.pump();
      expect(find.textContaining('التراجع ٧ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٤١٠ > ٣٨٤
      await tester.pump();
      final Text preview = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe8-preview-text-v55')),
      );
      expect(
        preview.data,
        'التراجع ٨ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، نقل، إنشاء',
      );
      expect(preview.maxLines, lessThanOrEqualTo(2));
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[8]);
    });

    testWidgets('below/at threshold cancels; capped by what exists', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview8V55(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف'),
              SukoonUndoEntryV49(label: 'نقل مجلد'),
            ],
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview8-v55')),
      );
      TestGesture gesture = await tester.startGesture(center);
      await gesture.moveBy(const Offset(-48, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(undoSteps, isEmpty);

      gesture = await tester.startGesture(center + const Offset(220, 0));
      await gesture.moveBy(const Offset(-460, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوتين: نقل، إنشاء'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[2]);
    });

    testWidgets('redo is the reverse swipe, up to eight', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview8V55(
            entries: <SukoonUndoEntryV49>[
              for (final SukoonUndoEntryV49 e in entries())
                SukoonUndoEntryV49(label: e.label, undone: true),
            ],
            onUndoSteps: (_) {},
            onRedoSteps: redoSteps.add,
          ),
          width: 500,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview8-v55')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(410, 0)); // past ٣٨٤
      await tester.pump();
      expect(find.textContaining('الإعادة ٨ خطوات'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[8]);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview8V55(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview8-v55')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(100, 0),
      );
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[1]);

      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview8-v55')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview8V55(
            entries: const <SukoonUndoEntryV49>[
              SukoonUndoEntryV49(label: 'إنشاء ملف', undone: true),
              SukoonUndoEntryV49(label: 'نقل مجلد'),
            ],
            onUndoSteps: rtlUndo.add,
            onRedoSteps: rtlRedo.add,
          ),
          width: 500,
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('undo-swipe-preview8-v55')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(rtlUndo, <int>[1]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(rtlRedo, <int>[1]);
    });
  });

  group('SukoonControlAuditV55', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV55Version, '55.0.0');
      expect(SukoonControlAuditV55.controlNames, hasLength(4));
      expect(SukoonControlAuditV55.check().passed, isTrue);
      expect(SukoonControlAuditV55.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV55.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV55.passes(
          accentCount: 1,
          glow: true,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isFalse,
      );
    });
  });
}
