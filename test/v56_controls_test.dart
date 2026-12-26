import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
// Public export on purpose: the sheets open through the fork's
// showModalBottomSheet, which needs the fork MaterialApp's
// localizations — exactly how the demo screens host these controls.
import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v56 controls gen 17 — pure seven-room transition
// (all / some / none together, pending, done, midnight wrap,
// instant, empty, abbreviated room labels), self-describing
// bundle (Arabic README + CHANGELOG + CONTRIBUTING + CSV +
// Markdown + manifest agreeing, checksums cover CONTRIBUTING,
// shares summing to ١٠٠٠٠, deterministic, sanitized base name,
// throws, verify catches tampered/missing README, CHANGELOG or
// CONTRIBUTING), per room+slot merge learner (separate
// confidence/history per (room, slot), another room/slot never
// teaches, tie teaches nothing) and per room+slot learned merge
// (≥٦٠٠‰ in that room+slot decides with a reason naming room
// and slot, below it auto rules, manual always wins),
// seven-room island widget (two rows ٤+٣, tap names the room in
// full, ٩٢٪, no overflow), bundle sheet (README + CHANGELOG +
// CONTRIBUTING previews, one host call, confirm/cancel draft),
// merge-learn-per-room-slot sheet (learned reason names room +
// slot, chip override records into that room+slot only on
// confirm, cancel teaches nothing, defaults never teach), undo
// swipe ١–٩ compact stages with abbreviated labels + visible
// counter chip + cancel + redo + cap + LTR + keyboard, audit.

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

/// Seven rooms, all inside their ramps at ٧:٤٥ (minute ٤٦٥); the
/// sixth has a long name to exercise abbreviation.
List<SukoonRoomSceneV56> _rooms() => const <SukoonRoomSceneV56>[
  SukoonRoomSceneV56(
    name: 'المعيشة',
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 24,
    startMinute: 420,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV56(
    name: 'النوم',
    fromScene: 'نوم',
    toScene: 'قراءة',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 450,
    durationMinutes: 30,
  ),
  SukoonRoomSceneV56(
    name: 'المكتب',
    fromScene: 'هدوء',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 440,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV56(
    name: 'المطبخ',
    fromScene: 'صباح',
    toScene: 'طبخ',
    fromTemp: 21,
    toTemp: 25,
    startMinute: 400,
    durationMinutes: 120,
  ),
  SukoonRoomSceneV56(
    name: 'الأطفال',
    fromScene: 'لعب',
    toScene: 'مذاكرة',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 435,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV56(
    name: 'غرفة الضيوف الكبيرة',
    fromScene: 'هدوء',
    toScene: 'استقبال',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 430,
    durationMinutes: 70,
  ),
  SukoonRoomSceneV56(
    name: 'المخزن',
    fromScene: 'هدوء',
    toScene: 'ترتيب',
    fromTemp: 18,
    toTemp: 20,
    startMinute: 445,
    durationMinutes: 40,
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
List<SukoonScheduleSlotV56> _source() => const <SukoonScheduleSlotV56>[
  SukoonScheduleSlotV56(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV56(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV56(label: 'رياضة', minute: 360, enabled: true, temp: 21),
];

List<SukoonScheduleSlotV56> _target() => const <SukoonScheduleSlotV56>[
  SukoonScheduleSlotV56(label: 'صباحًا', minute: 420, enabled: false, temp: 20),
  SukoonScheduleSlotV56(label: 'مساءً', minute: 1170, enabled: false, temp: 20),
  SukoonScheduleSlotV56(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];

/// A learner taught «استخدام المصدر» for خانة صباحًا ٧:٠٠ three
/// times IN غرفة النوم only (that room + that slot).
SukoonMergeLearnerPerRoomSlotV56 _taughtLearner() {
  final SukoonMergeLearnerPerRoomSlotV56 learner =
      SukoonMergeLearnerPerRoomSlotV56();
  for (int i = 0; i < 3; i++) {
    learner.recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      resolution: SukoonConflictResolutionV56.useSource,
    );
  }
  return learner;
}

void main() {
  group('sukoonSevenRoomTransitionV56 pure', () {
    test('all seven transitioning together at ٧:٤٥', () {
      final SukoonSevenRoomTransitionV56 r = sukoonSevenRoomTransitionV56(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states, hasLength(7));
      expect(r.allTogether, isTrue);
      expect(r.allTransitioning, isTrue);
      expect(r.transitioningCount, 7);
      expect(r.summary, 'الغرف السبع تنتقل الآن معًا');
      expect(r.states[0].progress, 0.75);
      expect(r.states[0].currentTemp, 23);
      expect(r.states[1].progress, 0.5);
      expect(r.states[1].currentTemp, 20.5);
      expect(r.states[5].inTransition, isTrue);
      expect(r.states[6].inTransition, isTrue);
      expect(r.states[6].progress, 0.5);
      expect(r.states[6].currentTemp, 19);
      expect(r.finishingSoonest, isNotNull);
    });

    test('some transitioning names them; pending and done honest', () {
      final SukoonSevenRoomTransitionV56 early = sukoonSevenRoomTransitionV56(
        rooms: _rooms(),
        nowMinute: 410,
      );
      expect(early.allTogether, isFalse);
      expect(early.anyTransitioning, isTrue);
      expect(early.summary, contains('المطبخ'));
      final SukoonSevenRoomTransitionV56 before = sukoonSevenRoomTransitionV56(
        rooms: _rooms(),
        nowMinute: 300,
      );
      expect(before.anyTransitioning, isFalse);
      expect(before.summary, contains('لا انتقال الآن'));
      final SukoonSevenRoomTransitionV56 after = sukoonSevenRoomTransitionV56(
        rooms: _rooms(),
        nowMinute: 600,
      );
      expect(after.summary, 'اكتمل انتقال كل الغرف');
      expect(after.averageProgress, 1);
    });

    test('midnight wrap, instant switch, empty', () {
      final SukoonSevenRoomTransitionV56 night = sukoonSevenRoomTransitionV56(
        rooms: const <SukoonRoomSceneV56>[
          SukoonRoomSceneV56(
            name: 'النوم',
            fromScene: 'سهر',
            toScene: 'نوم',
            fromTemp: 22,
            toTemp: 19,
            startMinute: 1410,
            durationMinutes: 60,
          ),
          SukoonRoomSceneV56(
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
      final SukoonSevenRoomTransitionV56 empty = sukoonSevenRoomTransitionV56(
        rooms: const <SukoonRoomSceneV56>[],
        nowMinute: 0,
      );
      expect(empty.summary, 'لا غرف بعد');
      expect(empty.allTogether, isFalse);
    });

    test('room labels abbreviate without losing short names', () {
      expect(sukoonAbbreviateRoomLabelV56('المعيشة'), 'المعيشة');
      expect(sukoonAbbreviateRoomLabelV56('غرفة الضيوف الكبيرة'), 'الضيوف…');
      expect(
        sukoonAbbreviateRoomLabelV56('غرفة الضيوف الكبيرة').runes.length,
        lessThanOrEqualTo(9),
      );
      final SukoonSevenRoomTransitionV56 r = sukoonSevenRoomTransitionV56(
        rooms: _rooms(),
        nowMinute: 465,
      );
      expect(r.states[5].line, contains('غرفة الضيوف الكبيرة'));
      expect(r.states[5].shortLine, startsWith('الضيوف…:'));
    });
  });

  group('SukoonSevenRoomLiveIslandV56 widget', () {
    testWidgets('seven cells in two rows ٤+٣; tap names room in full', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> taps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonSevenRoomLiveIslandV56(
            rooms: _rooms(),
            nowMinute: 465,
            onRoomTap: taps.add,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('الغرف السبع تنتقل الآن معًا'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('seven-room-cells-row-v56-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('seven-room-cells-row-v56-1')),
        findsOneWidget,
      );
      for (int i = 0; i < 7; i++) {
        expect(
          find.byKey(ValueKey<String>('seven-room-row-v56-$i')),
          findsOneWidget,
        );
        expect(
          tester
              .getSize(find.byKey(ValueKey<String>('seven-room-row-v56-$i')))
              .height,
          greaterThanOrEqualTo(48),
        );
      }
      // Two rows: cells ٠–٣ share a top, cells ٤–٦ sit below them.
      double topOf(int i) => tester
          .getTopLeft(find.byKey(ValueKey<String>('seven-room-row-v56-$i')))
          .dy;
      expect(topOf(1), topOf(0));
      expect(topOf(3), topOf(0));
      expect(topOf(4), greaterThan(topOf(0)));
      expect(topOf(6), topOf(4));
      // Abbreviated long name on the cell; full name named on tap.
      expect(find.text('الضيوف…'), findsOneWidget);
      expect(find.textContaining('المحددة: المعيشة'), findsOneWidget);
      final Size island = tester.getSize(
        find.byKey(const ValueKey<String>('seven-room-island-v56')),
      );
      expect(island.width, closeTo(350 * 0.92, 0.5));

      await tester.tap(
        find.byKey(const ValueKey<String>('seven-room-row-v56-5')),
      );
      await tester.pump();
      expect(taps, <int>[5]);
      expect(
        find.textContaining('المحددة: غرفة الضيوف الكبيرة'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('seven-room-row-v56-6')),
      );
      await tester.pump();
      expect(taps, <int>[5, 6]);
      expect(find.textContaining('المحددة: المخزن'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, <int>[5, 6, 6]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark + pending rooms render without overflow at ٣٩٠', (
      WidgetTester tester,
    ) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonSevenRoomLiveIslandV56(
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
        find.byKey(const ValueKey<String>('seven-room-island-v56')),
      );
      expect(island.width, lessThanOrEqualTo(390));
    });
  });

  group('sukoonCompareBundleContributingV56 pure', () {
    SukoonExportBundleContributingV56 bundle() =>
        sukoonCompareBundleContributingV56(
          title: 'مقارنة الاستهلاك',
          periods: _periods(),
          rangeStart: 20,
          rangeEnd: 80,
          unit: 'واط',
          changelogEntries: const <String>['أضيف سجل التغييرات إلى الحزمة'],
          contributingEntries: const <String>['راجع دليل المساهمة قبل التعديل'],
        );

    test('README+CHANGELOG+CONTRIBUTING first, then data+manifest', () {
      final SukoonExportBundleContributingV56 b = bundle();
      expect(b.files, hasLength(6));
      expect(b.filenames, <String>[
        'README.md',
        'CHANGELOG.md',
        'CONTRIBUTING.md',
        'sukoon-compare.csv',
        'sukoon-compare.md',
        'manifest.json',
      ]);
      expect(b.readme.content, contains('CHANGELOG.md'));
      expect(b.readme.content, contains('CONTRIBUTING.md'));
      expect(b.readme.content, contains('FNV-1a'));
      expect(b.readme.content, contains('ليست توقيعًا'));
      expect(b.changelog.content, contains('# سجل التغييرات'));
      expect(b.changelog.content, contains('الإصدار ٥٦٫٠٫٠'));
      expect(b.changelog.content, contains('أضيف سجل التغييرات إلى الحزمة'));
      expect(b.changelog.content, contains('CONTRIBUTING.md'));
      expect(b.changelog.content, contains('الحالية'));
      expect(b.contributing.name, 'CONTRIBUTING.md');
      expect(b.contributing.content, contains('# المساهمة في حزمة المقارنة'));
      expect(b.contributing.content, contains('## كيف تساهم'));
      expect(b.contributing.content, contains('## كيف تتحقق من الحزمة'));
      expect(b.contributing.content, contains('FNV-1a'));
      expect(b.contributing.content, contains('ليست توقيعًا رقميًا'));
      expect(
        b.contributing.content,
        contains('راجع دليل المساهمة قبل التعديل'),
      );
      expect(b.contributing.content, contains('الحالية'));
      expect(b.csv.mime, 'text/csv');
      expect(b.markdown.name, 'sukoon-compare.md');
      final Map<String, Object?> manifest =
          jsonDecode(b.manifestJson) as Map<String, Object?>;
      expect(manifest['schema'], 'sukoon.compare-bundle/56');
      expect(manifest['readme'], 'README.md');
      expect(manifest['changelog'], 'CHANGELOG.md');
      expect(manifest['contributing'], 'CONTRIBUTING.md');
      expect(manifest['shareBasisPointsTotal'], 10000);
      final List<Object?> files = manifest['files']! as List<Object?>;
      expect(files, hasLength(6));
      for (final Object? entry in files) {
        final Map<String, Object?> e = entry! as Map<String, Object?>;
        if (e['self'] == true) continue;
        final SukoonBundleFileV56 f = b.files.firstWhere(
          (SukoonBundleFileV56 x) => x.name == e['name'],
        );
        expect(e['bytes'], sukoonBundleBytesV56(f.content));
        expect(e['checksum'], sukoonBundleChecksumV56(f.content));
      }
      expect(sukoonVerifyBundleManifestV56(b), isEmpty);
    });

    test('verify catches tampered/missing README, CHANGELOG, CONTRIBUTING', () {
      final SukoonExportBundleContributingV56 b = bundle();
      SukoonExportBundleContributingV56 tamper(String name) =>
          SukoonExportBundleContributingV56(
            files: <SukoonBundleFileV56>[
              for (final SukoonBundleFileV56 f in b.files)
                f.name == name ? f.copyWith(content: '${f.content}عبث') : f,
            ],
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV56(tamper('README.md')),
        contains('بصمة مختلفة: README.md'),
      );
      expect(
        sukoonVerifyBundleManifestV56(tamper('CHANGELOG.md')),
        contains('بصمة مختلفة: CHANGELOG.md'),
      );
      expect(
        sukoonVerifyBundleManifestV56(tamper('CONTRIBUTING.md')),
        contains('بصمة مختلفة: CONTRIBUTING.md'),
      );
      final SukoonExportBundleContributingV56 missingChangelog =
          SukoonExportBundleContributingV56(
            files: b.files
                .where((SukoonBundleFileV56 f) => f.name != 'CHANGELOG.md')
                .toList(),
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV56(missingChangelog),
        contains('ملف مفقود: CHANGELOG.md'),
      );
      final SukoonExportBundleContributingV56 missingReadme =
          SukoonExportBundleContributingV56(
            files: b.files
                .where((SukoonBundleFileV56 f) => f.name != 'README.md')
                .toList(),
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV56(missingReadme),
        contains('ملف مفقود: README.md'),
      );
      final SukoonExportBundleContributingV56 missingContributing =
          SukoonExportBundleContributingV56(
            files: b.files
                .where((SukoonBundleFileV56 f) => f.name != 'CONTRIBUTING.md')
                .toList(),
            manifestJson: b.manifestJson,
          );
      expect(
        sukoonVerifyBundleManifestV56(missingContributing),
        contains('ملف مفقود: CONTRIBUTING.md'),
      );
    });

    test('deterministic; zero range gives zero shares; throws', () {
      final SukoonExportBundleContributingV56 a = bundle();
      final SukoonExportBundleContributingV56 b = bundle();
      expect(a, b);
      expect(a.manifestJson, b.manifestJson);
      final SukoonExportBundleContributingV56 empty =
          sukoonCompareBundleContributingV56(
            title: 'فارغة',
            periods: _periods(),
            rangeStart: 200,
            rangeEnd: 300,
            unit: 'واط',
          );
      expect(empty.manifestMap['shareBasisPointsTotal'], 0);
      expect(sukoonVerifyBundleManifestV56(empty), isEmpty);
      expect(
        () => sukoonCompareBundleContributingV56(
          title: ' ',
          periods: _periods(),
          rangeStart: 0,
          rangeEnd: 1,
          unit: 'واط',
        ),
        throwsArgumentError,
      );
      expect(
        () => sukoonCompareBundleContributingV56(
          title: 'x',
          periods: _periods(),
          rangeStart: 5,
          rangeEnd: 1,
          unit: 'واط',
        ),
        throwsArgumentError,
      );
      final SukoonExportBundleContributingV56 named =
          sukoonCompareBundleContributingV56(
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

  group('SukoonRangeCompareBundleContributingV56 widget', () {
    testWidgets('sheet previews README+CHANGELOG+CONTRIBUTING, exports', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<SukoonExportBundleContributingV56> exported =
          <SukoonExportBundleContributingV56>[];
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleContributingV56(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v56')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v56')),
        findsOneWidget,
      );
      expect(find.textContaining('sukoon.compare-bundle/56'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('range-sheet-readme-v56')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-changelog-v56')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('range-sheet-contributing-v56')),
        findsOneWidget,
      );
      expect(find.textContaining('سجل التغييرات'), findsWidgets);
      expect(find.textContaining('CONTRIBUTING.md'), findsWidgets);

      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v56')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-export-v56')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-export-v56')),
      );
      await tester.pump();
      expect(exported, hasLength(1));
      expect(exported.single.files, hasLength(6));
      expect(exported.single.filenames.first, 'README.md');
      expect(exported.single.filenames[1], 'CHANGELOG.md');
      expect(exported.single.filenames[2], 'CONTRIBUTING.md');
      expect(sukoonVerifyBundleManifestV56(exported.single), isEmpty);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v56')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-confirm-v56')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('range-compare-sheet-v56')),
        findsNothing,
      );
      expect(
        find.byKey(
          const ValueKey<String>('range-compare-bundle-filenames-v56'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel discards the draft range', (WidgetTester tester) async {
      _big(tester);
      await tester.pumpWidget(
        _app(
          SukoonRangeCompareBundleContributingV56(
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
        find.byKey(const ValueKey<String>('range-compare-sheet-button-v56')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-seed0-up-v56')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v56')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('range-sheet-cancel-v56')),
      );
      await tester.pumpAndSettle();
      expect(find.text('٢٠ – ٨٠ واط'), findsOneWidget);
    });
  });

  group('SukoonMergeLearnerPerRoomSlotV56 pure', () {
    test('separate confidence and history per room + slot', () {
      final SukoonMergeLearnerPerRoomSlotV56 learner = _taughtLearner();
      // Same room, different slot; same slot, different room.
      learner.recordManualChoice(
        roomName: 'النوم',
        label: 'مساءً',
        minute: 1170,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      learner.recordManualChoice(
        roomName: 'المعيشة',
        label: 'صباحًا',
        minute: 420,
        resolution: SukoonConflictResolutionV56.keepTarget,
      );
      expect(learner.learnedRooms, <String>['النوم', 'المعيشة']);
      expect(learner.learnedSlotsForRoom('النوم'), <String>[
        'صباحًا@420',
        'مساءً@1170',
      ]);
      expect(learner.totalChoices, 5);
      expect(learner.totalChoicesForRoom('النوم'), 4);
      expect(learner.totalChoicesForRoomSlot('النوم', 'صباحًا', 420), 3);
      expect(learner.totalChoicesForRoomSlot('النوم', 'مساءً', 1170), 1);
      expect(learner.totalChoicesForRoomSlot('النوم', 'صباحًا', 480), 0);
      expect(learner.totalChoicesForRoomSlot('المطبخ', 'صباحًا', 420), 0);
      expect(learner.useSourceCountForRoomSlot('النوم', 'صباحًا', 420), 3);
      expect(learner.keepTargetCountForRoomSlot('النوم', 'مساءً', 1170), 1);
      expect(
        learner.preferredResolutionForRoomSlot('النوم', 'صباحًا', 420),
        SukoonConflictResolutionV56.useSource,
      );
      expect(
        learner.preferredResolutionForRoomSlot('النوم', 'مساءً', 1170),
        SukoonConflictResolutionV56.keepTarget,
      );
      expect(
        learner.preferredResolutionForRoomSlot('المطبخ', 'صباحًا', 420),
        isNull,
      );
      expect(
        learner.confidencePermilleForRoomSlot('النوم', 'صباحًا', 420),
        1000,
      );
      expect(learner.confidencePermilleForRoomSlot('النوم', 'صباحًا', 480), 0);
      expect(learner.historyForRoom('النوم'), hasLength(4));
      expect(learner.historyForRoomSlot('النوم', 'صباحًا', 420), hasLength(3));
      expect(learner.historyForRoomSlot('النوم', 'مساءً', 1170), hasLength(1));
      expect(
        learner.historyForRoomSlot('المعيشة', 'صباحًا', 420),
        hasLength(1),
      );
      expect(
        learner.explanationArForRoomSlot('النوم', 'صباحًا', 420),
        contains('«النوم»'),
      );
      expect(
        learner.explanationArForRoomSlot('النوم', 'صباحًا', 420),
        contains('صباحًا ٧:٠٠'),
      );
      expect(
        learner.explanationArForRoomSlot('المطبخ', 'صباحًا', 420),
        contains('لم يتعلّم'),
      );
      expect(learner.explanationArForRoom('النوم'), contains('مساءً'));
      expect(learner.explanationAr, contains('النوم'));
      expect(learner.explanationAr, contains('المعيشة'));
    });

    test('a tie in one room+slot teaches nothing there', () {
      final SukoonMergeLearnerPerRoomSlotV56 learner =
          SukoonMergeLearnerPerRoomSlotV56()
            ..recordManualChoice(
              roomName: 'النوم',
              label: 'صباحًا',
              minute: 420,
              resolution: SukoonConflictResolutionV56.useSource,
            )
            ..recordManualChoice(
              roomName: 'النوم',
              label: 'صباحًا',
              minute: 420,
              resolution: SukoonConflictResolutionV56.keepTarget,
            );
      expect(
        learner.preferredResolutionForRoomSlot('النوم', 'صباحًا', 420),
        isNull,
      );
      expect(
        learner.confidencePermilleForRoomSlot('النوم', 'صباحًا', 420),
        500,
      );
      expect(
        learner.explanationArForRoomSlot('النوم', 'صباحًا', 420),
        contains('تعادل'),
      );
    });

    test('clearRoomSlot forgets one slot; clearRoom one room', () {
      final SukoonMergeLearnerPerRoomSlotV56 learner = _taughtLearner()
        ..recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV56.keepTarget,
        )
        ..recordManualChoice(
          roomName: 'المعيشة',
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      learner.clearRoomSlot('النوم', 'صباحًا', 420);
      expect(learner.totalChoicesForRoomSlot('النوم', 'صباحًا', 420), 0);
      expect(learner.totalChoicesForRoomSlot('النوم', 'مساءً', 1140), 1);
      expect(learner.totalChoicesForRoom('النوم'), 1);
      expect(learner.history, hasLength(2));
      learner.clearRoom('النوم');
      expect(learner.totalChoicesForRoom('النوم'), 0);
      expect(learner.totalChoicesForRoom('المعيشة'), 1);
      expect(learner.history, hasLength(1));
    });
  });

  group('sukoonScheduleMergeLearnPerRoomSlotV56 pure', () {
    test('≥٦٠٠‰ in that room+slot decides, reason names both', () {
      final SukoonScheduleMergeLearnPerRoomSlotResultV56 r =
          sukoonScheduleMergeLearnPerRoomSlotV56(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
          );
      expect(r.roomName, 'النوم');
      expect(r.learnedCount, 1);
      expect(r.decisions, hasLength(1));
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV56.learnedPreference);
      expect(r.decisions.single.roomName, 'النوم');
      expect(r.decisions.single.reasonAr, contains('غرفة «النوم»'));
      expect(r.decisions.single.reasonAr, contains('خانة «صباحًا ٧:٠٠»'));
      expect(r.decisions.single.reasonAr, contains('١٠٠٠'));
      expect(r.decisions.single.conflict.roomName, 'النوم');
      expect(r.result.changedCount, 1);
      expect(r.result.addedCount, 1);
      expect(r.merged.first.temp, 22);
    });

    test('another room or another slot never decides here', () {
      // Taught in النوم/صباحًا, merging into المعيشة: no learned
      // decision; the announced auto rule (enabled wins) decides.
      final SukoonScheduleMergeLearnPerRoomSlotResultV56 otherRoom =
          sukoonScheduleMergeLearnPerRoomSlotV56(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'المعيشة',
          );
      expect(otherRoom.learnedCount, 0);
      expect(otherRoom.autoCount, 1);
      expect(
        otherRoom.decisions.single.rule,
        SukoonMergeAutoRuleV56.enabledWins,
      );
      // Taught strongly in النوم but for a DIFFERENT slot (مساءً):
      // the صباحًا conflict must not inherit that learning.
      final SukoonMergeLearnerPerRoomSlotV56 otherSlot =
          SukoonMergeLearnerPerRoomSlotV56();
      for (int i = 0; i < 3; i++) {
        otherSlot.recordManualChoice(
          roomName: 'النوم',
          label: 'مساءً',
          minute: 1170,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      final SukoonScheduleMergeLearnPerRoomSlotResultV56 r =
          sukoonScheduleMergeLearnPerRoomSlotV56(
            target: _target(),
            source: _source(),
            learner: otherSlot,
            roomName: 'النوم',
          );
      expect(r.learnedCount, 0);
      expect(r.decisions.single.rule, SukoonMergeAutoRuleV56.enabledWins);
      expect(r.merged.first.temp, 22);
    });

    test('below ٦٠٠‰ in that room+slot the suggestion is not applied', () {
      final SukoonMergeLearnerPerRoomSlotV56 learner =
          SukoonMergeLearnerPerRoomSlotV56();
      for (int i = 0; i < 4; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV56.keepTarget,
        );
      }
      for (int i = 0; i < 3; i++) {
        learner.recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV56.useSource,
        );
      }
      expect(
        learner.confidencePermilleForRoomSlot('النوم', 'صباحًا', 420),
        571,
      );
      final SukoonScheduleMergeLearnPerRoomSlotResultV56 r =
          sukoonScheduleMergeLearnPerRoomSlotV56(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
          );
      expect(r.learnedCount, 0);
      expect(r.merged.first.temp, 22);
    });

    test('explicit manual resolution always beats the learner', () {
      final SukoonScheduleMergeLearnPerRoomSlotResultV56 r =
          sukoonScheduleMergeLearnPerRoomSlotV56(
            target: _target(),
            source: _source(),
            learner: _taughtLearner(),
            roomName: 'النوم',
            resolutions: const <String, SukoonConflictResolutionV56>{
              'صباحًا': SukoonConflictResolutionV56.keepTarget,
            },
          );
      expect(r.manualCount, 1);
      expect(r.learnedCount, 0);
      expect(r.result.changedCount, 0);
      expect(r.merged.first.temp, 20);
      expect(r.decisions.single.reasonAr, contains('النوم'));
      expect(r.decisions.single.reasonAr, contains('صباحًا'));
    });
  });

  group('SukoonRoomScheduleMergeLearnPerRoomSlotV56 widget', () {
    testWidgets('sheet reason names room+slot; override teaches it', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerPerRoomSlotV56 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomSlotResultV56> applied =
          <SukoonScheduleMergeLearnPerRoomSlotResultV56>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotV56(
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
        find.byKey(const ValueKey<String>('merge-learn-open-v56')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('merge-learn-sheet-v56')),
        findsOneWidget,
      );
      expect(find.textContaining('تعلّم في غرفة «النوم»'), findsWidgets);
      expect(find.textContaining('خانة «صباحًا ٧:٠٠»'), findsWidgets);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>('merge-learn-conflict-0-keep-v56'),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-conflict-0-keep-v56')),
      );
      await tester.pump();
      // Nothing is learned until confirm.
      expect(learner.keepTargetCountForRoom('النوم'), 0);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v56')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v56')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.roomName, 'النوم');
      expect(applied.single.manualCount, 1);
      expect(applied.single.result.changedCount, 0);
      // Recorded into النوم + خانة صباحًا only.
      expect(learner.keepTargetCountForRoom('النوم'), 1);
      expect(learner.keepTargetCountForRoomSlot('النوم', 'صباحًا', 420), 1);
      expect(learner.totalChoicesForRoomSlot('النوم', 'مساءً', 1170), 0);
      expect(learner.totalChoicesForRoom('النوم'), 4);
      expect(learner.totalChoicesForRoom('المعيشة'), 0);
    });

    testWidgets('cancel teaches nothing; defaults never teach', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final SukoonMergeLearnerPerRoomSlotV56 learner = _taughtLearner();
      final List<SukoonScheduleMergeLearnPerRoomSlotResultV56> applied =
          <SukoonScheduleMergeLearnPerRoomSlotResultV56>[];
      await tester.pumpWidget(
        _app(
          SukoonRoomScheduleMergeLearnPerRoomSlotV56(
            target: _target(),
            source: _source(),
            learner: learner,
            roomName: 'النوم',
            onApply: applied.add,
          ),
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v56')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-conflict-0-keep-v56')),
      );
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-cancel-v56')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-cancel-v56')),
      );
      await tester.pumpAndSettle();
      expect(applied, isEmpty);
      expect(learner.totalChoicesForRoom('النوم'), 3);

      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-open-v56')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v56')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('merge-learn-confirm-v56')),
      );
      await tester.pumpAndSettle();
      expect(applied, hasLength(1));
      expect(applied.single.learnedCount, 1);
      expect(learner.totalChoicesForRoom('النوم'), 3);
    });
  });

  group('SukoonUndoSwipePreview9V56 widget', () {
    List<SukoonUndoEntryV49> entries() => const <SukoonUndoEntryV49>[
      SukoonUndoEntryV49(label: 'تعديل إعدادات'),
      SukoonUndoEntryV49(label: 'إنشاء ملف'),
      SukoonUndoEntryV49(label: 'نقل مجلد'),
      SukoonUndoEntryV49(label: 'حذف ٣ ملفات'),
      SukoonUndoEntryV49(label: 'إعادة تسمية'),
      SukoonUndoEntryV49(label: 'ضغط أرشيف'),
      SukoonUndoEntryV49(label: 'أرشفة صور'),
      SukoonUndoEntryV49(label: 'تصدير نسخة'),
      SukoonUndoEntryV49(label: 'حفظ نسخة'),
    ];

    test('compact thresholds 48…432, offset capped, abbreviations', () {
      expect(SukoonUndoSwipePreview9V56.commitThreshold, 48);
      expect(SukoonUndoSwipePreview9V56.twoStepThreshold, 96);
      expect(SukoonUndoSwipePreview9V56.threeStepThreshold, 144);
      expect(SukoonUndoSwipePreview9V56.fourStepThreshold, 192);
      expect(SukoonUndoSwipePreview9V56.fiveStepThreshold, 240);
      expect(SukoonUndoSwipePreview9V56.sixStepThreshold, 288);
      expect(SukoonUndoSwipePreview9V56.sevenStepThreshold, 336);
      expect(SukoonUndoSwipePreview9V56.eightStepThreshold, 384);
      expect(SukoonUndoSwipePreview9V56.nineStepThreshold, 432);
      expect(SukoonUndoSwipePreview9V56.stageThresholds, hasLength(9));
      expect(SukoonUndoSwipePreview9V56.stageThresholds.last, 432);
      expect(SukoonUndoSwipePreview9V56.maxOffsetPx, lessThan(21));
      expect(sukoonAbbreviateActionLabelV56('إعادة تسمية'), 'تسمية');
      expect(sukoonAbbreviateActionLabelV56('حفظ نسخة'), 'حفظ');
      expect(sukoonAbbreviateActionLabelV56('حذف ٣ ملفات'), 'حذف');
      expect(sukoonAbbreviateActionLabelV56('حذف'), 'حذف');
    });

    testWidgets('preview ١→٩ abbreviated + counter; commits nine', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview9V56(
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
      // Counter chip visible at rest.
      expect(
        find.byKey(const ValueKey<String>('undo-swipe9-counter-v56')),
        findsOneWidget,
      );
      expect(find.text('٠/٩'), findsOneWidget);

      final Offset start =
          tester.getCenter(
            find.byKey(const ValueKey<String>('undo-swipe-preview9-v56')),
          ) +
          const Offset(220, 0);
      final TestGesture gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(-60, 0)); // past ٤٨
      await tester.pump();
      expect(find.textContaining('التراجع خطوة: حفظ'), findsOneWidget);
      expect(find.text('١/٩'), findsOneWidget);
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
      expect(find.text('٥/٩'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٣١٠
      await tester.pump();
      expect(find.textContaining('التراجع ٦ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٣٦٠ > ٣٣٦
      await tester.pump();
      expect(find.textContaining('التراجع ٧ خطوات'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٤١٠ > ٣٨٤
      await tester.pump();
      expect(find.textContaining('التراجع ٨ خطوات'), findsOneWidget);
      expect(find.text('٨/٩'), findsOneWidget);
      await gesture.moveBy(const Offset(-50, 0)); // ٤٦٠ > ٤٣٢
      await tester.pump();
      final Text preview = tester.widget<Text>(
        find.byKey(const ValueKey<String>('undo-swipe9-preview-text-v56')),
      );
      expect(
        preview.data,
        'التراجع ٩ خطوات: حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، نقل، '
        'إنشاء، إعدادات',
      );
      expect(preview.maxLines, lessThanOrEqualTo(2));
      expect(find.text('٩/٩'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump();
      expect(undoSteps, <int>[9]);
      expect(find.text('٠/٩'), findsOneWidget);
    });

    testWidgets('below/at threshold cancels; capped by what exists', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview9V56(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview9-v56')),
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

    testWidgets('redo is the reverse swipe, up to nine', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> redoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview9V56(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview9-v56')),
      );
      final TestGesture gesture = await tester.startGesture(
        center - const Offset(220, 0),
      );
      await gesture.moveBy(const Offset(460, 0)); // past ٤٣٢
      await tester.pump();
      expect(find.textContaining('الإعادة ٩ خطوات'), findsOneWidget);
      expect(find.text('٩/٩'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(redoSteps, <int>[9]);
    });

    testWidgets('LTR mirrors; keyboard commits one step each way', (
      WidgetTester tester,
    ) async {
      _big(tester);
      final List<int> undoSteps = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview9V56(
            entries: entries(),
            onUndoSteps: undoSteps.add,
            onRedoSteps: (_) {},
          ),
          width: 500,
          rtl: false,
        ),
      );
      final Offset center = tester.getCenter(
        find.byKey(const ValueKey<String>('undo-swipe-preview9-v56')),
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
        find.byKey(const ValueKey<String>('undo-swipe-preview9-v56')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(undoSteps, <int>[1, 1]);

      final List<int> rtlUndo = <int>[];
      final List<int> rtlRedo = <int>[];
      await tester.pumpWidget(
        _app(
          SukoonUndoSwipePreview9V56(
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
        find.byKey(const ValueKey<String>('undo-swipe-preview9-v56')),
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

  group('SukoonControlAuditV56', () {
    test('version stamp and audit clears the ≤٥/٣٠ gate', () {
      expect(sukoonControlsV56Version, '56.0.0');
      expect(SukoonControlAuditV56.controlNames, hasLength(4));
      expect(SukoonControlAuditV56.check().passed, isTrue);
      expect(SukoonControlAuditV56.check().totalPoints, lessThanOrEqualTo(5));
      expect(
        SukoonControlAuditV56.passes(
          accentCount: 1,
          glow: false,
          gradientText: false,
          emojiIcons: false,
          minTouchTarget: 48,
        ),
        isTrue,
      );
      expect(
        SukoonControlAuditV56.passes(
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
