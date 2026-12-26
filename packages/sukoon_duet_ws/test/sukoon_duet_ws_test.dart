// Sukoon Duet WS tests: real loopback WebSocket round-trips
// against the reference room server (ping -> estimate, cue
// broadcast), backoff math, and protocol encode/decode.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_duet_ws/sukoon_duet_ws.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// flutter_test replaces HttpClient with a 400-mock; restore the
/// real one so WebSocket.connect reaches the loopback server.
class _RealHttpOverrides extends HttpOverrides {}

void main() {
  setUpAll(() {
    HttpOverrides.global = _RealHttpOverrides();
  });

  group('backoff', () {
    test('doubles from base and caps', () {
      expect(sukoonDuetBackoff(0), const Duration(milliseconds: 500));
      expect(sukoonDuetBackoff(1), const Duration(seconds: 1));
      expect(sukoonDuetBackoff(2), const Duration(seconds: 2));
      expect(sukoonDuetBackoff(20), const Duration(seconds: 15));
    });
  });

  group('protocol', () {
    test('start cue encode/decode round-trips', () {
      const SukoonDuetStartCue cue = SukoonDuetStartCue(
        cueId: 'take-1',
        startAtServerMs: 1700000004000,
        countInBeats: 4,
        bpm: 96,
      );
      final SukoonDuetStartCue? back = SukoonDuetWsTransport.decodeStartCue(
        SukoonDuetWsTransport.encodeStartCue(cue),
      );
      expect(back, isNotNull);
      expect(back!.cueId, 'take-1');
      expect(back.startAtServerMs, 1700000004000);
      expect(back.bpm, 96);
      expect(
        SukoonDuetWsTransport.decodeStartCue(<String, Object?>{'type': 'x'}),
        isNull,
      );
    });
  });

  group('loopback room', () {
    late SukoonDuetWsRoomServer server;
    late SukoonDuetWsTransport a;
    late SukoonDuetWsTransport b;

    setUp(() async {
      server = SukoonDuetWsRoomServer();
      await server.start();
      a = SukoonDuetWsTransport(uri: server.uri, autoReconnect: false);
      b = SukoonDuetWsTransport(uri: server.uri, autoReconnect: false);
    });

    tearDown(() async {
      await a.close();
      await b.close();
      await server.close();
    });

    test('ping round-trip feeds the v28 estimator', () async {
      final SukoonClockSyncEstimate estimate = await a.syncClock(rounds: 6);
      expect(estimate.usedSampleCount, greaterThanOrEqualTo(3));
      // Same machine, same clock: offset must be near zero and the
      // round trip small on loopback.
      expect(estimate.offsetMs.abs(), lessThan(50));
      expect(estimate.bestRttMs, lessThan(100));
      expect(a.state, SukoonDuetWsState.connected);
    });

    test('start cue from one singer reaches the other', () async {
      await b.connect();
      final Future<SukoonDuetStartCue> heard = b.onStartCue.first.timeout(
        const Duration(seconds: 5),
      );
      await a.sendStartCue(
        const SukoonDuetStartCue(
          cueId: 'take-7',
          startAtServerMs: 1700000009000,
          countInBeats: 4,
          bpm: 90,
        ),
      );
      final SukoonDuetStartCue cue = await heard;
      expect(cue.cueId, 'take-7');
      expect(cue.startAtServerMs, 1700000009000);
    });

    test('server clock offset is recovered within uncertainty', () async {
      // A server whose clock runs 250ms ahead of the client.
      final SukoonDuetWsRoomServer ahead = SukoonDuetWsRoomServer(
        nowMs: () => DateTime.now().microsecondsSinceEpoch / 1000.0 + 250,
      );
      await ahead.start();
      final SukoonDuetWsTransport t = SukoonDuetWsTransport(
        uri: ahead.uri,
        autoReconnect: false,
      );
      try {
        final SukoonClockSyncEstimate estimate = await t.syncClock(rounds: 8);
        expect(estimate.offsetMs, closeTo(250, 40));
      } finally {
        await t.close();
        await ahead.close();
      }
    });

    test('closed transport refuses to reconnect', () async {
      await a.connect();
      await a.close();
      expect(a.state, SukoonDuetWsState.closed);
      expect(a.ping(), throwsA(isA<SukoonDuetWsException>()));
    });
  });
}
