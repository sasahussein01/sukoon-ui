// Sukoon UI v27 smart tests: rejection prediction + voice adapter,
// sleep-morning link, duet scheduling + live adapter, playlist deep
// link, archive hub data (all legacy hubs, ship gate ≤5/30).
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

SukoonRejectionPredictor seeded() {
  final SukoonRejectionPredictor p = SukoonRejectionPredictor(
    clock: () => DateTime(2026, 12, 26, 9),
  );
  for (int d = 1; d <= 12; d++) {
    final DateTime day = DateTime(2026, 12, 26).subtract(Duration(days: d));
    p.record(
      SukoonRejectionEvent(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(day.year, day.month, day.day, 9),
        outcome: d.isEven
            ? SukoonNotificationOutcome.rejected
            : SukoonNotificationOutcome.dismissed,
      ),
    );
    p.record(
      SukoonRejectionEvent(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(day.year, day.month, day.day, 19),
        outcome: SukoonNotificationOutcome.opened,
      ),
    );
    p.record(
      SukoonRejectionEvent(
        appId: 'messages',
        channelId: 'family',
        at: DateTime(day.year, day.month, day.day, 9),
        outcome: SukoonNotificationOutcome.opened,
      ),
    );
  }
  return p;
}

void main() {
  group('rejection prediction', () {
    test('promo at 9am is deferred/digested with high probability', () {
      final SukoonRejectionPrediction pred = seeded().predict(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(2026, 12, 26, 9),
      );
      expect(pred.rejectionProbability, greaterThan(0.55));
      expect(pred.action, isNot(SukoonRejectionAction.deliverNow));
      expect(pred.factors, isNotEmpty);
      expect(pred.explanationAr, contains('٪'));
      expect(pred.sampleSize, 24);
    });

    test('family at 9am delivers now', () {
      final SukoonRejectionPrediction pred = seeded().predict(
        appId: 'messages',
        channelId: 'family',
        at: DateTime(2026, 12, 26, 9),
      );
      expect(pred.action, SukoonRejectionAction.deliverNow);
      expect(pred.rejectionProbability, lessThan(0.45));
    });

    test('urgent always delivers, override is declared', () {
      final SukoonRejectionPrediction pred = seeded().predict(
        appId: 'shop',
        channelId: 'promo',
        urgency: SukoonNotificationUrgency.urgent,
        at: DateTime(2026, 12, 26, 9),
      );
      expect(pred.action, SukoonRejectionAction.deliverNow);
      expect(pred.urgentOverride, isTrue);
      expect(pred.headlineAr, contains('عاجل'));
    });

    test('quiet hours send non-urgent to digest', () {
      final SukoonRejectionPrediction pred = seeded().predict(
        appId: 'messages',
        channelId: 'family',
        at: DateTime(2026, 12, 26, 2),
      );
      expect(pred.action, SukoonRejectionAction.addToDigest);
    });

    test('best hour is the opened hour, not quiet', () {
      final int hour = seeded().bestHour(
        appId: 'shop',
        channelId: 'promo',
        from: DateTime(2026, 12, 26, 9),
      );
      expect(hour, 19);
    });

    test('unknown pair starts near 0.5 and says so', () {
      final SukoonRejectionPrediction pred = SukoonRejectionPredictor().predict(
        appId: 'new',
        channelId: 'x',
        at: DateTime(2026, 12, 26, 12),
      );
      expect(pred.rejectionProbability, inInclusiveRange(0.3, 0.7));
      expect(pred.explanationAr, contains('مفيش تاريخ'));
    });

    test('history JSON round-trips, corrupt data never throws', () {
      final SukoonRejectionPredictor p = seeded();
      final SukoonRejectionPredictor back =
          SukoonRejectionPredictor.decodeHistory(p.encodeHistory());
      expect(back.history.length, p.history.length);
      expect(
        SukoonRejectionPredictor.decodeHistory('not json').history,
        isEmpty,
      );
      expect(
        SukoonRejectionPredictor.decodeHistory('{"events":[1,2]}').history,
        isEmpty,
      );
    });
  });

  group('voice explanation adapter', () {
    test('script is spoken through the adapter, specific and short', () async {
      final SukoonRecordingVoiceAdapter adapter = SukoonRecordingVoiceAdapter();
      final SukoonVoiceExplanation voice = SukoonVoiceExplanation(
        adapter: adapter,
      );
      final SukoonRejectionPrediction pred = seeded().predict(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(2026, 12, 26, 9),
      );
      final String script = await voice.explain(pred);
      expect(adapter.spokenScripts, <String>[script]);
      expect(script, contains('في المية'));
      expect(script.split(' ').length, lessThan(45));
      expect(script, isNot(contains('٪'))); // TTS-friendly
    });
  });

  group('sleep debt morning link', () {
    SukoonSleepDebt debt() => SukoonSleepDebt(
      nights: <SukoonSleepNight>[
        for (int i = 0; i < 7; i++)
          SukoonSleepNight(
            date: DateTime(2026, 12, 20 + i),
            actualHours: <double>[7.5, 6.8, 7.1, 6.4, 7.9, 6.6, 6.9][i],
          ),
      ],
    );

    test('summary leads with debt, island shows, nap capped', () {
      final SukoonMorningSleepSummary s = SukoonMorningSleepLink(
        sleepDebt: debt(),
      ).summarize();
      expect(s.debtHours, greaterThan(2));
      expect(s.heroLineAr, contains('دين النوم'));
      expect(s.showInIsland, isTrue);
      expect(s.islandTextAr, contains('نام'));
      expect(s.napLineAr, isNotNull);
      expect(s.napLineAr, contains('قبل ٣ العصر'));
      expect(s.summaryLinesAr.length, 3);
    });

    test('rested sleeper: island stays quiet, no nap', () {
      final SukoonMorningSleepSummary s = SukoonMorningSleepLink(
        sleepDebt: SukoonSleepDebt(
          nights: <SukoonSleepNight>[
            for (int i = 0; i < 5; i++)
              SukoonSleepNight(
                date: DateTime(2026, 12, 21 + i),
                actualHours: 8.2,
              ),
          ],
        ),
      ).summarize();
      expect(s.showInIsland, isFalse);
      expect(s.napLineAr, isNull);
      expect(s.heroLineAr, contains('مفيش دين'));
    });
  });

  group('duet scheduling + live adapter', () {
    SukoonDuetScheduler scheduler() => const SukoonDuetScheduler(
      singers: <SukoonDuetAvailability>[
        SukoonDuetAvailability(
          singerId: 'sara',
          nameAr: 'سارة',
          utcOffsetMinutes: 120,
          windows: <(int, int, int)>[
            (4, 19 * 60, 22 * 60),
            (5, 19 * 60, 22 * 60),
          ],
        ),
        SukoonDuetAvailability(
          singerId: 'omar',
          nameAr: 'عمر',
          utcOffsetMinutes: 180,
          windows: <(int, int, int)>[
            (4, 20 * 60, 23 * 60),
            (5, 20 * 60, 23 * 60),
          ],
        ),
        SukoonDuetAvailability(
          singerId: 'layan',
          nameAr: 'ليان',
          utcOffsetMinutes: 0,
          windows: <(int, int, int)>[
            (4, 17 * 60, 20 * 60),
            (5, 17 * 60, 20 * 60),
          ],
        ),
      ],
    );

    test('finds a slot that is evening for all three cities', () {
      // 2026-12-31 is a Thursday (weekday 4).
      final List<SukoonDuetSlot> slots = scheduler().propose(
        fromUtc: DateTime.utc(2026, 12, 28, 10),
      );
      expect(slots, isNotEmpty);
      final SukoonDuetSlot slot = slots.first;
      expect(slot.localLabelsAr.length, 3);
      expect(slot.score, greaterThan(0.8));
      // 17:00 UTC = 19:00 Cairo, 20:00 Riyadh, 17:00 London.
      expect(slot.utcStart.hour, 17);
    });

    test('no common window returns empty, honestly', () {
      const SukoonDuetScheduler none = SukoonDuetScheduler(
        singers: <SukoonDuetAvailability>[
          SukoonDuetAvailability(
            singerId: 'a',
            nameAr: 'أ',
            utcOffsetMinutes: 0,
            windows: <(int, int, int)>[(1, 8 * 60, 9 * 60)],
          ),
          SukoonDuetAvailability(
            singerId: 'b',
            nameAr: 'ب',
            utcOffsetMinutes: 0,
            windows: <(int, int, int)>[(2, 8 * 60, 9 * 60)],
          ),
        ],
      );
      expect(none.propose(fromUtc: DateTime.utc(2026, 12, 28)), isEmpty);
    });

    test('part rotation is fair across sessions', () {
      final SukoonDuetScheduler s = scheduler();
      final Set<SukoonDuetPart> saraParts = <SukoonDuetPart>{
        for (int i = 0; i < 3; i++) s.rotateParts(i)['sara']!,
      };
      expect(saraParts.length, 3); // never stuck with one part
    });

    test('live adapter snapshot verdict by latency spread', () async {
      final SukoonMockDuetLiveAdapter adapter = SukoonMockDuetLiveAdapter(
        onlineSingerIds: const <String>{'sara', 'omar'},
        latencyMsBySinger: const <String, int>{'sara': 38, 'omar': 96},
        clock: () => DateTime(2026, 12, 26, 18),
      );
      final SukoonDuetLiveSnapshot snap = await adapter.snapshot();
      expect(snap.latencySpreadMs, 58);
      expect(snap.verdictAr, contains('تتعوّض'));
    });
  });

  group('weekly playlist deep link', () {
    SukoonWeeklySharePlaylist playlist() => SukoonWeeklySharePlaylist(
      titleAr: 'قائمة أسبوع الهدوء',
      weekLabelAr: 'أسبوع ٢٦ ديسمبر',
      tracks: const <SukoonShareTrack>[
        SukoonShareTrack(
          id: 't1',
          titleAr: 'بيانو الغروب',
          artistAr: 'سارة الحلبي',
          genreAr: 'بيانو',
          moodAr: 'هادئ',
          plays: 14,
          likes: 9,
          skips: 0,
          durationMinutes: 4,
        ),
        SukoonShareTrack(
          id: 't2',
          titleAr: 'مطر على الشباك',
          artistAr: 'ليان عمر',
          genreAr: 'أكوستيك',
          moodAr: 'دافئ',
          plays: 11,
          likes: 8,
          skips: 1,
          durationMinutes: 3.6,
        ),
      ],
    );

    test('encode/open round-trips the playlist', () {
      final String link = SukoonPlaylistDeepLink.encode(
        playlist(),
        issuedAt: DateTime(2026, 12, 26, 18),
      );
      expect(link, startsWith('sukoon://playlist/v1.'));
      final SukoonPlaylistOpenResult result = SukoonPlaylistDeepLink.open(
        link,
        now: DateTime(2026, 12, 27, 9),
      );
      expect(result.ok, isTrue);
      expect(result.playlist!.tracks.length, 2);
      expect(result.playlist!.tracks.first.titleAr, 'بيانو الغروب');
    });

    test('tampered payload is rejected by checksum', () {
      final String link = SukoonPlaylistDeepLink.encode(
        playlist(),
        issuedAt: DateTime(2026, 12, 26, 18),
      );
      final String broken = link.replaceFirst('v1.', 'v1.A');
      final SukoonPlaylistOpenResult result = SukoonPlaylistDeepLink.open(
        broken,
        now: DateTime(2026, 12, 27),
      );
      expect(result.ok, isFalse);
      expect(result.messageAr, contains('ناقص'));
    });

    test('expired link says so; foreign link rejected', () {
      final String link = SukoonPlaylistDeepLink.encode(
        playlist(),
        issuedAt: DateTime(2026, 12, 1),
      );
      expect(
        SukoonPlaylistDeepLink.open(link, now: DateTime(2026, 12, 26)).ok,
        isFalse,
      );
      expect(SukoonPlaylistDeepLink.open('https://example.com/x').ok, isFalse);
    });

    test('share text carries count, duration and link', () {
      final String text = SukoonPlaylistDeepLink.shareTextAr(
        playlist(),
        issuedAt: DateTime(2026, 12, 26, 18),
      );
      expect(text, contains('2 أغنية'));
      expect(text, contains('sukoon://playlist/'));
    });
  });

  group('archive hubs v11-v26 rebuilt', () {
    test('all 16 legacy hubs present, after ≤5/30 ship gate', () {
      expect(sukoonArchiveHubsV27.length, 16);
      final Set<int> versions = sukoonArchiveHubsV27
          .map((SukoonArchiveHubData h) => h.version)
          .toSet();
      expect(versions, <int>{for (int v = 11; v <= 26; v++) v});
      for (final SukoonArchiveHubData hub in sukoonArchiveHubsV27) {
        expect(hub.scoreAfter, lessThanOrEqualTo(5), reason: 'v${hub.version}');
        expect(hub.scoreAfter, lessThan(hub.scoreBefore));
        expect(hub.rows.length, greaterThanOrEqualTo(3));
        // Specific copy: hero carries a digit (Arabic or Latin).
        expect(
          RegExp(r'[0-9٠-٩]').hasMatch(hub.heroAr + hub.heroValue),
          isTrue,
          reason: 'v${hub.version} hero must be specific',
        );
      }
    });

    test('lookup by version', () {
      expect(sukoonArchiveHubV27(14)!.scoreBefore, 13);
      expect(sukoonArchiveHubV27(99), isNull);
    });
  });

  group('v27 widgets render (solid, ledger)', () {
    testWidgets('rejection card + morning card + schedule card', (
      WidgetTester tester,
    ) async {
      final SukoonRejectionPrediction pred = seeded().predict(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(2026, 12, 26, 9),
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                SukoonRejectionPredictionCard(prediction: pred),
                SukoonMorningSleepCard(
                  summary: SukoonMorningSleepLink(
                    sleepDebt: SukoonSleepDebt(
                      nights: <SukoonSleepNight>[
                        SukoonSleepNight(
                          date: DateTime(2026, 12, 26),
                          actualHours: 6.5,
                        ),
                      ],
                    ),
                  ).summarize(),
                ),
                const SukoonDuetScheduleCard(slots: <SukoonDuetSlot>[]),
              ],
            ),
          ),
        ),
      );
      expect(find.textContaining('توقع الرفض'), findsOneWidget);
      expect(find.textContaining('صباحك من نومك'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonArchiveHubScreenV27(data: sukoonArchiveHubV27(14)!),
        ),
      );
      expect(find.textContaining('13 ← 2'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
