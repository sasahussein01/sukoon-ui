// Sukoon UI v23 part B — synced lyrics/karaoke, smart playlists,
// music share card/payload, contextual live activities
// (sports/flight/navigation) with contextual priority.
//
// NOTE: imports the v23 sources directly because the public exports
// in lib/sukoon_ui.dart are added by the parent integration step;
// after that, these can switch to package:sukoon_ui/sukoon_ui.dart.
// (v23's SukoonLyricLine intentionally shadows v21's — hide one when
// exporting both.)
import 'dart:convert' show jsonDecode;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v23/sukoon_live_context_v23.dart';
import 'package:sukoon_ui/src/sukoon/v23/sukoon_music_v23.dart';

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: SizedBox(width: 390, height: 844, child: child),
  ),
);

void main() {
  group('v23 lyrics sync engine', () {
    final SukoonLyricsSync sync = SukoonLyricsSync(<SukoonLyricLine>[
      // Deliberately unsorted: the engine sorts.
      const SukoonLyricLine(time: Duration(seconds: 20), text: 'سطر ثالث أخير'),
      const SukoonLyricLine(
        time: Duration(seconds: 10),
        text: 'على مهل يمشي الليل',
        translation: 'Slowly the night walks',
      ),
      const SukoonLyricLine(time: Duration(seconds: 30), text: 'خاتمة'),
    ], trackDuration: const Duration(seconds: 40));

    test('lines are sorted, intro has no active line', () {
      expect(sync.lines.first.time, const Duration(seconds: 10));
      expect(sync.activeIndexAt(Duration.zero), -1);
      expect(sync.activeLineAt(const Duration(seconds: 9)), isNull);
      expect(sync.nextLineAt(Duration.zero)?.text, 'على مهل يمشي الليل');
      expect(SukoonLyricsSync(const <SukoonLyricLine>[]).isEmpty, isTrue);
      expect(
        SukoonLyricsSync(const <SukoonLyricLine>[])
            .karaokeAt(const Duration(seconds: 5)),
        SukoonKaraokeProgress.none,
      );
    });

    test('active line by position, boundaries inclusive', () {
      expect(sync.activeIndexAt(const Duration(seconds: 10)), 0);
      expect(sync.activeIndexAt(const Duration(seconds: 19)), 0);
      expect(sync.activeIndexAt(const Duration(seconds: 20)), 1);
      expect(sync.activeIndexAt(const Duration(minutes: 5)), 2);
      expect(sync.nextLineAt(const Duration(seconds: 35)), isNull);
    });

    test('line progress uses next line / track end as the span', () {
      expect(sync.lineProgressAt(const Duration(seconds: 15)), 0.5);
      expect(sync.lineProgressAt(const Duration(seconds: 5)), 0);
      expect(sync.lineProgressAt(const Duration(seconds: 35)), 0.5);
      expect(sync.lineProgressAt(const Duration(seconds: 99)), 1);
    });

    test('karaoke word progress is length-weighted', () {
      // Line 0 spans 10s–20s, words: على(3) مهل(3) يمشي(4) الليل(5),
      // weights +1 => 4,4,5,6 of 19. At 15s lineProgress=0.5,
      // which lands inside word 2 (يمشي, span 8/19..13/19).
      final SukoonKaraokeProgress k = sync.karaokeAt(
        const Duration(seconds: 15),
      );
      expect(k.lineIndex, 0);
      expect(k.wordIndex, 2);
      expect(k.sungWords, 2);
      expect(k.wordProgress, closeTo((0.5 - 8 / 19) / (5 / 19), 0.001));
      // First instant: first word, no progress yet.
      final SukoonKaraokeProgress start = sync.karaokeAt(
        const Duration(seconds: 10),
      );
      expect(start.wordIndex, 0);
      expect(start.wordProgress, 0);
      // Past the end: last word fully sung.
      final SukoonKaraokeProgress end = sync.karaokeAt(
        const Duration(seconds: 99),
      );
      expect(end.lineIndex, 2);
      expect(end.wordIndex, 0);
      expect(end.wordProgress, 1);
    });

    test('LRC parse: stamps, translation, repeats, offset, metadata', () {
      final List<SukoonLyricLine> lines = SukoonLyricsSync.parseLrc('''
[ti:أغنية]
[ar:فنان]
[offset:+1000]
[00:11.00]على مهل | Slowly now
[00:20.50][01:20.50]الكورس
untimed noise
[00:30]خاتمة
''');
      // offset +1000ms shifts lyrics 1s earlier.
      expect(lines.length, 4);
      expect(lines[0].time, const Duration(seconds: 10));
      expect(lines[0].text, 'على مهل');
      expect(lines[0].translation, 'Slowly now');
      expect(lines[1].time, const Duration(milliseconds: 19500));
      expect(lines[2].time, const Duration(seconds: 29));
      expect(lines[3].time, const Duration(milliseconds: 79500));
      expect(lines[3].text, 'الكورس');
    });

    test('LRC round-trips through toLrc', () {
      final SukoonLyricsSync round = SukoonLyricsSync(
        SukoonLyricsSync.parseLrc(sync.toLrc()),
      );
      expect(round.length, sync.length);
      expect(round.lines[0].text, sync.lines[0].text);
      expect(round.lines[0].translation, 'Slowly the night walks');
      expect(round.lines[1].time, const Duration(seconds: 20));
    });

    test('lyric line JSON round-trips', () {
      const SukoonLyricLine line = SukoonLyricLine(
        time: Duration(seconds: 7),
        text: 'نص',
        translation: 'text',
        endTime: Duration(seconds: 12),
      );
      expect(SukoonLyricLine.fromJson(line.toJson()), line);
    });
  });

  group('v23 smart playlists', () {
    final DateTime now = DateTime(2026, 12, 26, 19); // evening

    test('dayparts cover the clock, night wraps midnight', () {
      expect(SukoonDaypart.fromHour(6), SukoonDaypart.dawn);
      expect(SukoonDaypart.fromHour(9), SukoonDaypart.morning);
      expect(SukoonDaypart.fromHour(14), SukoonDaypart.afternoon);
      expect(SukoonDaypart.fromHour(19), SukoonDaypart.evening);
      expect(SukoonDaypart.fromHour(23), SukoonDaypart.night);
      expect(SukoonDaypart.fromHour(2), SukoonDaypart.night);
      expect(SukoonDaypart.night.containsHour(4), isTrue);
      expect(SukoonDaypart.night.containsHour(12), isFalse);
    });

    test('rules filter by mood, energy, genre and daypart', () {
      const SukoonSmartPlaylistRules rules = SukoonSmartPlaylistRules(
        moods: <SukoonTrackMood>{SukoonTrackMood.calm},
        maxEnergy: 0.5,
        genres: <String>{'طرب'},
      );
      final SukoonSmartPlaylist p = SukoonSmartPlaylistGenerator.generate(
        SukoonSmartTrack.samples,
        rules,
        now: now,
      );
      // t1 (calm طرب 0.22) and t5 (melancholy+calm طرب 0.28) survive.
      expect(p.tracks.map((SukoonSmartTrack t) => t.id).toSet(), <String>{
        't1',
        't5',
      });
      expect(p.reasonAr, contains('هادئ'));
      expect(p.totalDuration.inSeconds, 252 + 320);
      expect(p.averageEnergy, closeTo(0.25, 0.001));
    });

    test('presets behave: evening wind-down, workout order', () {
      final SukoonSmartPlaylist evening = SukoonSmartPlaylistGenerator.generate(
        SukoonSmartTrack.samples,
        SukoonSmartPlaylistRules.eveningWindDown,
        now: now,
      );
      expect(evening.name, 'سكون المساء');
      expect(
        evening.tracks.map((SukoonSmartTrack t) => t.id),
        containsAll(<String>['t4', 't5']),
      );
      expect(
        evening.tracks.every((SukoonSmartTrack t) => t.energy <= 0.6),
        isTrue,
      );

      final SukoonSmartPlaylist workout = SukoonSmartPlaylistGenerator.generate(
        SukoonSmartTrack.samples,
        SukoonSmartPlaylistRules.workout,
        now: now,
      );
      // energyDesc: t8 (0.94) before t3 (0.88).
      expect(
        workout.tracks.map((SukoonSmartTrack t) => t.id).toList(),
        <String>['t8', 't3'],
      );
    });

    test('forNow picks the current daypart, generation is capped', () {
      final SukoonSmartPlaylistRules rules = SukoonSmartPlaylistRules.forNow(
        now,
      );
      expect(rules.dayparts, <SukoonDaypart>{SukoonDaypart.evening});

      final SukoonSmartPlaylist capped = SukoonSmartPlaylistGenerator.generate(
        SukoonSmartTrack.samples,
        const SukoonSmartPlaylistRules(maxTracks: 3),
        now: now,
      );
      expect(capped.trackCount, 3);
      // Deterministic: same input, same order.
      final SukoonSmartPlaylist again = SukoonSmartPlaylistGenerator.generate(
        SukoonSmartTrack.samples,
        const SukoonSmartPlaylistRules(maxTracks: 3),
        now: now,
      );
      expect(
        again.tracks.map((SukoonSmartTrack t) => t.id).toList(),
        capped.tracks.map((SukoonSmartTrack t) => t.id).toList(),
      );
    });

    test('freshness guard and min play count filter', () {
      final List<SukoonSmartTrack> library = <SukoonSmartTrack>[
        SukoonSmartTrack(
          id: 'a',
          title: 'أ',
          artist: 'فنان',
          playCount: 10,
          lastPlayedAt: now.subtract(const Duration(hours: 1)),
        ),
        SukoonSmartTrack(
          id: 'b',
          title: 'ب',
          artist: 'فنان',
          playCount: 10,
          lastPlayedAt: now.subtract(const Duration(days: 3)),
        ),
        const SukoonSmartTrack(
          id: 'c',
          title: 'ج',
          artist: 'فنان',
          playCount: 0,
        ),
      ];
      final SukoonSmartPlaylist p = SukoonSmartPlaylistGenerator.generate(
        library,
        const SukoonSmartPlaylistRules(
          minPlayCount: 5,
          excludePlayedWithin: Duration(hours: 12),
        ),
        now: now,
      );
      expect(p.tracks.single.id, 'b');
    });

    test('empty result explains itself, score favours close energy', () {
      final SukoonSmartPlaylist p = SukoonSmartPlaylistGenerator.generate(
        SukoonSmartTrack.samples,
        const SukoonSmartPlaylistRules(genres: <String>{'روك'}),
        now: now,
      );
      expect(p.isEmpty, isTrue);
      expect(p.averageEnergy, 0);
      expect(p.summaryAr, contains('0'));

      const SukoonSmartPlaylistRules rules = SukoonSmartPlaylistRules(
        moods: <SukoonTrackMood>{SukoonTrackMood.calm},
        targetEnergy: 0.3,
      );
      const SukoonSmartTrack close = SukoonSmartTrack(
        id: 'x',
        title: 'قريب',
        artist: 'فنان',
        moods: <SukoonTrackMood>{SukoonTrackMood.calm},
        energy: 0.3,
      );
      const SukoonSmartTrack far = SukoonSmartTrack(
        id: 'y',
        title: 'بعيد',
        artist: 'فنان',
        moods: <SukoonTrackMood>{SukoonTrackMood.calm},
        energy: 0.95,
      );
      expect(rules.score(close), greaterThan(rules.score(far)));
    });
  });

  group('v23 music share payload', () {
    const SukoonMusicSharePayload payload = SukoonMusicSharePayload(
      title: 'نسيم الفجر',
      artist: 'ليان الحارة',
      album: 'حكايات الحارة',
      position: Duration(minutes: 1, seconds: 30),
      duration: Duration(minutes: 4),
      lyricLine: 'على مهلٍ يمشي الليل',
      url: 'https://example.com/track/1',
    );

    test('progress, JSON and text payloads', () {
      expect(payload.progress, closeTo(0.375, 0.0001));
      expect(payload.progressLabel, '1:30 / 4:00');

      final Map<String, Object?> json =
          jsonDecode(payload.toJsonString()) as Map<String, Object?>;
      expect(json['type'], 'sukoon.music.share');
      expect(json['title'], 'نسيم الفجر');
      expect(json['positionMs'], 90000);
      expect(SukoonMusicSharePayload.fromJson(json), payload);

      final String text = payload.toShareText();
      expect(text, contains('أستمع الآن إلى «نسيم الفجر»'));
      expect(text, contains('1:30 / 4:00'));
      expect(text, contains('على مهلٍ يمشي الليل'));
      expect(text, contains('https://example.com/track/1'));
    });

    test('generator helpers and unknown duration', () {
      final SukoonMusicSharePayload p = SukoonMusicShareGenerator.fromTrack(
        SukoonSmartTrack.samples.first,
        position: const Duration(seconds: 42),
      );
      expect(p.title, 'نسيم الفجر');
      expect(p.duration, const Duration(minutes: 4, seconds: 12));
      expect(
        SukoonMusicShareGenerator.text(title: 'أ', artist: 'ب'),
        contains('«أ» — ب'),
      );
      expect(
        const SukoonMusicSharePayload(title: 'أ', artist: 'ب').progress,
        0,
      );
    });
  });

  group('v23 contextual priority', () {
    final DateTime now = DateTime(2026, 12, 26, 19);
    final SukoonSportsLive match = SukoonSportsLive.sample;
    final SukoonFlightLive flight = SukoonFlightLive.sample(now);
    const SukoonNavigationLive nav = SukoonNavigationLive.sample;

    test('driving: navigation leads, match is suppressed', () {
      final SukoonContextualDecision d = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[match, flight, nav],
        SukoonLiveContext(isDriving: true, now: now),
      );
      expect(d.winner!.item, nav);
      expect(d.reasonAr, contains('تقود'));
      final SukoonContextualScore sports = d.ranked.firstWhere(
        (SukoonContextualScore s) => s.item is SukoonSportsLive,
      );
      expect(sports.suppressed, isTrue);
      expect(d.ranked.last.item, match);
    });

    test('at the airport: boarding flight leads', () {
      final SukoonContextualDecision d = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[match, flight, nav],
        SukoonLiveContext(atAirport: true, now: now),
      );
      expect(d.winner!.item, flight);
      expect(d.reasonAr, contains('المطار'));
    });

    test('decisive late match beats a merely scheduled flight', () {
      final SukoonFlightLive scheduled = flight.copyWith(
        status: SukoonFlightStatus.scheduled,
      );
      // Departure is 35 min out in the sample; push it far away by
      // rebuilding with a later clock instead: evaluate 3h earlier.
      final SukoonContextualDecision d = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[scheduled, match],
        SukoonLiveContext(now: now.subtract(const Duration(hours: 3))),
      );
      expect(d.winner!.item, match);
      expect(d.reasonAr, contains('الدقائق الأخيرة'));
    });

    test('focus suppresses the match unless it is decisive', () {
      final SukoonSportsLive quiet = match.copyWith(
        minute: 30,
        phase: SukoonMatchPhase.firstHalf,
      );
      final SukoonContextualDecision d = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[quiet, flight],
        SukoonLiveContext(focusMode: SukoonFocusMode.work, now: now),
      );
      expect(d.winner!.item, flight);
      expect(d.islandMode, SukoonIslandMode.compact);
      final SukoonContextualScore sports = d.ranked.firstWhere(
        (SukoonContextualScore s) => s.item is SukoonSportsLive,
      );
      expect(sports.suppressed, isTrue);

      // The decisive sample match is quieted but not suppressed.
      final SukoonContextualScore decisive = SukoonContextualPriority.score(
        match,
        SukoonLiveContext(focusMode: SukoonFocusMode.work, now: now),
      );
      expect(decisive.suppressed, isFalse);
    });

    test('critical battery shrinks island, essentials survive', () {
      final SukoonContextualDecision d = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[match, nav],
        SukoonLiveContext(isDriving: true, batteryPercent: 8, now: now),
      );
      expect(d.winner!.item, nav);
      // Urgent winner (imminent turn while driving) keeps compact.
      expect(d.islandMode, SukoonIslandMode.compact);
      final SukoonContextualScore sports = d.ranked.firstWhere(
        (SukoonContextualScore s) => s.item is SukoonSportsLive,
      );
      expect(sports.suppressed, isTrue);
      expect(sports.reasonsAr.join(), contains('البطارية'));

      // Without an urgent winner, critical battery means minimal.
      final SukoonContextualDecision calm = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[
          match.copyWith(minute: 20, phase: SukoonMatchPhase.firstHalf),
        ],
        SukoonLiveContext(batteryPercent: 5, now: now),
      );
      expect(calm.islandMode, SukoonIslandMode.minimal);
      // Still never blank while something is live.
      expect(calm.winner, isNotNull);
    });

    test('cancelled flight is urgent; finished/landed sink', () {
      final SukoonFlightLive cancelled = flight.copyWith(
        status: SukoonFlightStatus.cancelled,
      );
      final SukoonContextualDecision d = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[match, cancelled],
        SukoonLiveContext(focusMode: SukoonFocusMode.sleep, now: now),
      );
      expect(d.winner!.item, cancelled);
      expect(d.reasonAr, contains('أُلغيت'));

      final SukoonSportsLive finished = match.copyWith(
        minute: 90,
        phase: SukoonMatchPhase.finished,
      );
      final SukoonFlightLive landed = flight.copyWith(
        status: SukoonFlightStatus.landed,
      );
      final SukoonContextualDecision done = SukoonContextualPriority.evaluate(
        <SukoonContextualLive>[finished, landed, nav],
        SukoonLiveContext(now: now),
      );
      expect(done.winner!.item, nav);
      expect(done.ranked.last.suppressed, isTrue);
    });

    test('flight/nav model helpers', () {
      expect(flight.minutesToDeparture(now), 35);
      expect(flight.progressAt(now), 0); // not departed yet
      expect(
        flight.progressAt(now.add(const Duration(hours: 2))),
        greaterThan(0),
      );
      expect(nav.isTurnImminent, isTrue);
      expect(nav.distanceToTurnLabelAr, '180 م');
      expect(nav.remainingLabelAr, '4.2 كم');
      expect(match.isDecisive, isTrue);
      expect(match.progress, closeTo(87 / 90, 0.001));
      expect(match.minuteLabelAr, contains('87'));
    });

    test('empty input decides nothing, calmly', () {
      final SukoonContextualDecision d = SukoonContextualPriority.evaluate(
        const <SukoonContextualLive>[],
        SukoonLiveContext(now: now),
      );
      expect(d.winner, isNull);
      expect(d.reasonAr, contains('لا نشاطات'));
    });
  });

  group('v23 widgets', () {
    testWidgets('synced lyrics highlight active line, tap seeks', (
      WidgetTester tester,
    ) async {
      int? tapped;
      await tester.pumpWidget(
        _host(
          SukoonSyncedLyricsView(
            position: const Duration(seconds: 16),
            height: 300,
            onLineTap: (SukoonLyricLine line, int index) => tapped = index,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('كلمات متزامنة'), findsOneWidget);
      // Active line (14s) shows its translation.
      expect(
        find.text('And an olive tree keeps the house its secrets'),
        findsOneWidget,
      );
      final Finder thirdLine = find.text('نسيمُ البحرِ يطرقُ بابَنا خفيفًا');
      await tester.ensureVisible(thirdLine);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(thirdLine);
      expect(tapped, 2);
    });

    testWidgets('smart playlist card shows name, reason, tracks', (
      WidgetTester tester,
    ) async {
      bool played = false;
      final SukoonSmartPlaylist playlist =
          SukoonSmartPlaylistGenerator.generate(
            SukoonSmartTrack.samples,
            SukoonSmartPlaylistRules.eveningWindDown,
            now: DateTime(2026, 12, 26, 19),
          );
      await tester.pumpWidget(
        _host(
          SukoonSmartPlaylistCard(
            playlist: playlist,
            onPlay: () => played = true,
          ),
        ),
      );
      expect(find.text('سكون المساء'), findsOneWidget);
      expect(find.textContaining('أغنية'), findsOneWidget);
      expect(find.text('قهوة المساء'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      expect(played, isTrue);
    });

    testWidgets('share card is square with song, progress, seed mark', (
      WidgetTester tester,
    ) async {
      bool shared = false;
      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topCenter,
            child: SukoonMusicShareCard(
              size: 320,
              payload: const SukoonMusicSharePayload(
                title: 'نسيم الفجر',
                artist: 'ليان الحارة',
                position: Duration(minutes: 1),
                duration: Duration(minutes: 4),
                lyricLine: 'على مهلٍ يمشي الليل',
              ),
              onShare: () => shared = true,
            ),
          ),
        ),
      );
      final Size size = tester.getSize(find.byType(SukoonMusicShareCard));
      expect(size.width, size.height);
      expect(find.text('نسيم الفجر'), findsOneWidget);
      expect(find.text('أستمع الآن'), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('4:00'), findsOneWidget);
      await tester.tap(find.text('مشاركة'));
      expect(shared, isTrue);
    });

    testWidgets('island cards render sports, flight, navigation', (
      WidgetTester tester,
    ) async {
      final DateTime now = DateTime(2026, 12, 26, 19);
      await tester.pumpWidget(
        _host(
          Column(
            children: <Widget>[
              const SukoonSportsLiveIslandCard(match: SukoonSportsLive.sample),
              const SizedBox(height: 12),
              SukoonFlightLiveIslandCard(
                flight: SukoonFlightLive.sample(now),
                now: now,
              ),
              const SizedBox(height: 12),
              const SukoonNavigationLiveIslandCard(
                navigation: SukoonNavigationLive.sample,
              ),
            ],
          ),
        ),
      );
      expect(find.text('الأهلي'), findsOneWidget);
      expect(find.text('2 - 1'), findsOneWidget);
      expect(find.text('CAI'), findsOneWidget);
      expect(find.text('DXB'), findsOneWidget);
      expect(find.textContaining('بوابة B7'), findsWidgets);
      expect(find.text('180 م'), findsOneWidget);
      expect(find.text('انعطف يمينًا إلى شارع التحرير'), findsOneWidget);
    });

    testWidgets('contextual island shows winner, reason, runners-up', (
      WidgetTester tester,
    ) async {
      final DateTime now = DateTime(2026, 12, 26, 19);
      SukoonContextualLive? selected;
      await tester.pumpWidget(
        _host(
          SukoonContextualLiveIsland(
            items: <SukoonContextualLive>[
              SukoonSportsLive.sample,
              SukoonFlightLive.sample(now),
              SukoonNavigationLive.sample,
            ],
            context: SukoonLiveContext(isDriving: true, now: now),
            onSelect: (SukoonContextualLive item) => selected = item,
          ),
        ),
      );
      // Driving => navigation card + Arabic reason.
      expect(find.text('180 م'), findsOneWidget);
      expect(find.textContaining('ملاحة أولًا'), findsOneWidget);
      expect(find.textContaining('تقود'), findsOneWidget);
      // Runner-up chip for the match is tappable.
      await tester.tap(find.textContaining('الأهلي 2 - 1 الزمالك'));
      expect(selected, isA<SukoonSportsLive>());
    });
  });
}
