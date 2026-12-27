// v71 design intelligence: clamps refuse ugly params, shelves and
// tool tree render, guard overlay is debug/force only.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: child,
        ),
      ),
    );

void main() {
  group('SukoonAccentGuard clamps', () {
    test('radius clamps into petal range 10..28', () {
      expect(SukoonAccentGuard.clampRadius(0), 10);
      expect(SukoonAccentGuard.clampRadius(4), 10);
      expect(SukoonAccentGuard.clampRadius(20), 20);
      expect(SukoonAccentGuard.clampRadius(60), 28);
      final petal = SukoonAccentGuard.petal(99);
      expect(petal.topLeft.x, 28);
      expect(petal.topRight.x, 10);
    });

    test('spacing snaps to rhythm grid', () {
      expect(SukoonRhythmGrid.snap(5), 4);
      expect(SukoonRhythmGrid.snap(7), 8);
      expect(SukoonRhythmGrid.snap(37), 32);
      expect(SukoonAccentGuard.snapSpacing(14), 12);
      expect(SukoonRhythmGrid.scale, [4, 8, 12, 16, 24, 32, 48]);
    });

    test('neon accent is calmed (saturation/lightness clamped)', () {
      const neon = Color(0xFF00FF41);
      final calm = SukoonAccentGuard.clampAccent(neon);
      final hsl = HSLColor.fromColor(calm);
      expect(hsl.saturation, lessThanOrEqualTo(0.56));
      expect(hsl.lightness, inInclusiveRange(0.23, 0.63));
      expect(calm, isNot(neon));
    });

    test('ink auto-choice passes AA on light and dark surfaces', () {
      final onLight = SukoonAccentGuard.inkFor(const Color(0xFFF7F5EE),
          world: SukoonHueWorld.sage);
      expect(SukoonAccentGuard.passesAA(onLight, const Color(0xFFF7F5EE)),
          isTrue);
      final onDark = SukoonAccentGuard.inkFor(const Color(0xFF121713),
          world: SukoonHueWorld.nightSage);
      expect(SukoonAccentGuard.passesAA(onDark, const Color(0xFF121713)),
          isTrue);
    });

    test('one-accent enforcement demotes extra accents', () {
      final out = SukoonAccentGuard.enforceOneAccent(
        [const Color(0xFF00FF41), const Color(0xFFFF00FF),
         const Color(0xFF0000FF)],
        SukoonHueWorld.sage,
      );
      expect(out.length, 3);
      expect(HSLColor.fromColor(out.first).saturation,
          lessThanOrEqualTo(0.56));
      expect(out[1], out[2]); // both demoted to the same muted tone
    });

    test('type scale has no letter-spacing and Arabic line heights', () {
      for (final s in [
        SukoonTypeTokens.display(Colors.black),
        SukoonTypeTokens.title(Colors.black),
        SukoonTypeTokens.body(Colors.black),
        SukoonTypeTokens.caption(Colors.black),
      ]) {
        expect(s.letterSpacing, isNull);
        expect(s.height, greaterThanOrEqualTo(1.35));
      }
      expect(SukoonTypeTokens.body(Colors.black).height, greaterThanOrEqualTo(1.6));
    });
  });

  testWidgets('music shelf renders title, tiles, see-all', (t) async {
    await t.pumpWidget(_wrap(const SukoonMixShelf(
      title: 'مزيج ليك',
      world: SukoonHueWorld.nightSage,
      playingIndex: 0,
      items: [
        SukoonArtworkData(title: 'هدوء الصباح', artist: 'مزيج سكون', seed: 0),
        SukoonArtworkData(title: 'رمال دافئة', artist: 'ليالي', seed: 1),
      ],
    )));
    expect(find.text('مزيج ليك'), findsOneWidget);
    expect(find.text('عرض الكل'), findsOneWidget);
    expect(find.text('هدوء الصباح'), findsOneWidget);
    expect(find.byType(SukoonArtworkTile), findsNWidgets(2));
    expect(find.byIcon(Icons.pause), findsOneWidget);
  });

  testWidgets('artwork tile size clamps to 120..180', (t) async {
    await t.pumpWidget(_wrap(const SukoonArtworkTile(
      data: SukoonArtworkData(title: 'x', artist: 'y'),
      size: 400,
    )));
    expect(t.getSize(find.byType(SukoonArtworkTile)).width, 180);
  });

  testWidgets('tool tree renders diff bars, files, statuses', (t) async {
    await t.pumpWidget(_wrap(const SingleChildScrollView(
      child: SukoonToolTree(steps: [
        SukoonToolStep(
          icon: Icons.edit_outlined,
          name: 'بناء الشاشة',
          added: 184,
          removed: 37,
          files: ['music_screen.dart'],
        ),
        SukoonToolStep(
          icon: Icons.upload_outlined,
          name: 'النشر',
          status: SukoonToolRunStatus.queued,
        ),
      ]),
    )));
    expect(find.text('+184'), findsOneWidget);
    expect(find.text('−37'), findsOneWidget);
    expect(find.text('music_screen.dart'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
  });

  testWidgets('thought summary collapses', (t) async {
    await t.pumpWidget(_wrap(const SukoonThoughtSummary(
      summary: 'اخترت نمط الرفوف وعالمًا واحدًا.',
      durationLabel: '٤٢ ثانية',
    )));
    expect(find.textContaining('اخترت نمط'), findsOneWidget);
    await t.tap(find.text('ملخص التفكير'));
    await t.pump();
    expect(find.textContaining('اخترت نمط'), findsNothing);
  });

  testWidgets('guard overlay shows when forced, score chip visible',
      (t) async {
    await t.pumpWidget(_wrap(const SukoonGuardOverlay(
      score: 3,
      forceShow: true,
      child: SizedBox.expand(child: Text('screen')),
    )));
    expect(find.textContaining('حارس السلوب'), findsOneWidget);
    expect(find.textContaining('3/30'), findsOneWidget);
  });

  testWidgets('floating dock selected seed + labels', (t) async {
    var tapped = -1;
    await t.pumpWidget(_wrap(SukoonFloatingDock(
      selectedIndex: 99, // clamps to last
      onTap: (i) => tapped = i,
      items: const [
        SukoonFloatingDockItem(icon: Icons.home_outlined, label: 'الرئيسية'),
        SukoonFloatingDockItem(icon: Icons.search, label: 'بحث'),
      ],
    )));
    expect(find.text('الرئيسية'), findsOneWidget);
    await t.tap(find.text('بحث'));
    expect(tapped, 1);
  });

  testWidgets('rhythm scaffold + smart button render', (t) async {
    await t.pumpWidget(_wrap(const SukoonRhythmScaffold(
      header: SukoonGreetingHeader(greeting: 'مساء الهدوء', name: 'أحمد'),
      sections: [
        Padding(
          padding: SukoonRhythmGrid.pagePadding,
          child: SukoonSmartButton(label: 'ابدأ الاستماع', accent: Color(0xFF00FF41)),
        ),
      ],
    )));
    expect(find.text('ابدأ الاستماع'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
  });
}
