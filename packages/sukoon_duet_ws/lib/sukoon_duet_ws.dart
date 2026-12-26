// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Duet WS — the real socket behind the v28 clock-sync math.
///
/// [SukoonDuetWsTransport] implements the library's
/// [SukoonDuetSocketTransport] over a real `dart:io` WebSocket:
/// four-timestamp ping/pong for [SukoonClockSyncEstimator],
/// start-cue send/receive, and reconnect with exponential backoff.
/// [SukoonDuetWsRoomServer] is a small reference server (ping
/// responder + cue broadcast) for tests and LAN rehearsals.
///
/// Wire protocol (JSON text frames):
///  * client -> server `{"type":"ping","id":N,"t0":clientMs}`
///  * server -> client `{"type":"pong","id":N,"t0":..,"t1":serverRecvMs,"t2":serverSendMs}`
///  * either way `{"type":"start_cue","cueId":"..",
///    "startAtServerMs":..,"countInBeats":4,"bpm":90}` — the room
///    server rebroadcasts cues to every other client.
///
/// Honest limits: `dart:io` means Android/iOS/desktop, NOT Flutter
/// Web. There is no auth, no room password, and no TLS termination
/// in the reference server — put it behind your own wss:// endpoint
/// with your own auth for anything public. Clock quality is still
/// bounded by network asymmetry; the estimator states its
/// uncertainty instead of hiding it.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:sukoon_ui/sukoon_ui.dart';

/// Connection lifecycle of [SukoonDuetWsTransport].
enum SukoonDuetWsState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  closed,
}

extension SukoonDuetWsStateX on SukoonDuetWsState {
  String get labelAr => switch (this) {
    SukoonDuetWsState.disconnected => 'مش متصل',
    SukoonDuetWsState.connecting => 'بيتصل',
    SukoonDuetWsState.connected => 'متصل',
    SukoonDuetWsState.reconnecting => 'بيعيد الاتصال',
    SukoonDuetWsState.closed => 'اتقفل',
  };
}

/// Transport failure with an Arabic, user-showable message.
class SukoonDuetWsException implements Exception {
  const SukoonDuetWsException(this.messageAr, [this.cause]);
  final String messageAr;
  final Object? cause;
  @override
  String toString() => messageAr;
}

/// Exponential backoff with a ceiling: base * 2^attempt, capped.
/// Pure and testable; jitter is added by the transport.
Duration sukoonDuetBackoff(
  int attempt, {
  Duration base = const Duration(milliseconds: 500),
  Duration cap = const Duration(seconds: 15),
}) {
  final int shift = attempt.clamp(0, 10);
  final int ms = math.min(base.inMilliseconds << shift, cap.inMilliseconds);
  return Duration(milliseconds: ms);
}

/// Real WebSocket transport for duet clock-sync.
///
/// Usage:
/// ```dart
/// final transport = SukoonDuetWsTransport(uri: Uri.parse('wss://…/duet'));
/// final sync = SukoonDuetClockSync(transport: transport);
/// final estimate = await sync.sync(rounds: 8);
/// print(estimate.verdictAr);
/// transport.onStartCue.listen((cue) { /* arm count-in */ });
/// ```
class SukoonDuetWsTransport implements SukoonDuetSocketTransport {
  SukoonDuetWsTransport({
    required this.uri,
    this.headers,
    this.pingTimeout = const Duration(seconds: 5),
    this.autoReconnect = true,
    this.maxReconnectAttempts = 8,
    double Function()? nowMs,
    math.Random? random,
  }) : _nowMs = nowMs ?? (() => DateTime.now().microsecondsSinceEpoch / 1000.0),
       _random = random ?? math.Random();

  /// ws:// or wss:// endpoint of the duet room.
  final Uri uri;

  /// Extra handshake headers (e.g. your auth token). The library
  /// never invents credentials; the host supplies them.
  final Map<String, dynamic>? headers;
  final Duration pingTimeout;
  final bool autoReconnect;
  final int maxReconnectAttempts;

  final double Function() _nowMs;
  final math.Random _random;

  WebSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  SukoonDuetWsState _state = SukoonDuetWsState.disconnected;
  bool _closedByUser = false;
  int _nextPingId = 1;
  int _reconnectAttempt = 0;
  Timer? _reconnectTimer;
  final Map<int, Completer<SukoonClockPingSample>> _pendingPings =
      <int, Completer<SukoonClockPingSample>>{};
  final Map<int, double> _pingSentAtMs = <int, double>{};

  final StreamController<SukoonDuetWsState> _stateController =
      StreamController<SukoonDuetWsState>.broadcast();
  final StreamController<SukoonDuetStartCue> _cueController =
      StreamController<SukoonDuetStartCue>.broadcast();

  SukoonDuetWsState get state => _state;
  Stream<SukoonDuetWsState> get onStateChanged => _stateController.stream;

  /// Start cues other singers (or the server) sent to the room.
  Stream<SukoonDuetStartCue> get onStartCue => _cueController.stream;

  void _setState(SukoonDuetWsState next) {
    _state = next;
    if (!_stateController.isClosed) _stateController.add(next);
  }

  /// Connects (or returns the live connection). Safe to call
  /// repeatedly; [ping] and [sendStartCue] call it for you.
  Future<void> connect() async {
    if (_closedByUser) {
      throw const SukoonDuetWsException('النقل اتقفل — اعمل واحد جديد');
    }
    if (_socket != null && _state == SukoonDuetWsState.connected) return;
    _setState(
      _reconnectAttempt > 0
          ? SukoonDuetWsState.reconnecting
          : SukoonDuetWsState.connecting,
    );
    try {
      final WebSocket socket = await WebSocket.connect(
        uri.toString(),
        headers: headers,
      );
      _socket = socket;
      _reconnectAttempt = 0;
      _setState(SukoonDuetWsState.connected);
      _subscription = socket.listen(
        _onMessage,
        onError: (Object e) => _onSocketGone(e),
        onDone: () => _onSocketGone(null),
        cancelOnError: true,
      );
    } on Object catch (e) {
      _socket = null;
      _setState(SukoonDuetWsState.disconnected);
      throw SukoonDuetWsException(
        'ما قدرناش نتصل بأوضة الدويتو على $uri — اتأكد من الشبكة والرابط',
        e,
      );
    }
  }

  void _onMessage(dynamic message) {
    if (message is! String) return; // protocol is JSON text only
    final Object? decoded;
    try {
      decoded = jsonDecode(message);
    } on FormatException {
      return; // foreign frame on a shared socket: ignore, don't crash
    }
    if (decoded is! Map<String, Object?>) return;
    switch (decoded['type']) {
      case 'pong':
        final int? id = (decoded['id'] as num?)?.toInt();
        if (id == null) return;
        final Completer<SukoonClockPingSample>? completer = _pendingPings
            .remove(id);
        final double? t0 = _pingSentAtMs.remove(id);
        if (completer == null || completer.isCompleted) return;
        final double t3 = _nowMs();
        final double? t1 = (decoded['t1'] as num?)?.toDouble();
        final double? t2 = (decoded['t2'] as num?)?.toDouble();
        if (t0 == null || t1 == null || t2 == null) {
          completer.completeError(
            const SukoonDuetWsException('رد المزامنة ناقص طوابع السيرفر'),
          );
          return;
        }
        completer.complete(
          SukoonClockPingSample(
            t0ClientSendMs: t0,
            t1ServerRecvMs: t1,
            t2ServerSendMs: t2,
            t3ClientRecvMs: t3,
          ),
        );
      case 'start_cue':
        final SukoonDuetStartCue? cue = decodeStartCue(decoded);
        if (cue != null && !_cueController.isClosed) _cueController.add(cue);
    }
  }

  void _onSocketGone(Object? error) {
    _socket = null;
    _subscription = null;
    // Pending pings can never complete on a dead socket: fail them
    // loudly instead of letting the estimator wait forever.
    final List<Completer<SukoonClockPingSample>> pending = _pendingPings.values
        .toList();
    _pendingPings.clear();
    _pingSentAtMs.clear();
    for (final Completer<SukoonClockPingSample> c in pending) {
      if (!c.isCompleted) {
        c.completeError(
          const SukoonDuetWsException('الاتصال وقع واحنا بنقيس الساعة'),
        );
      }
    }
    if (_closedByUser) {
      _setState(SukoonDuetWsState.closed);
      return;
    }
    _setState(SukoonDuetWsState.disconnected);
    if (autoReconnect && _reconnectAttempt < maxReconnectAttempts) {
      final Duration delay =
          sukoonDuetBackoff(_reconnectAttempt) +
          Duration(milliseconds: _random.nextInt(250));
      _reconnectAttempt++;
      _setState(SukoonDuetWsState.reconnecting);
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(delay, () {
        if (_closedByUser) return;
        // Failure here re-enters _onSocketGone via connect's throw
        // path only if the socket existed; guard explicitly.
        connect().catchError((Object _) {
          if (!_closedByUser &&
              autoReconnect &&
              _reconnectAttempt < maxReconnectAttempts) {
            _onSocketGone(null);
          }
        });
      });
    }
  }

  @override
  Future<SukoonClockPingSample> ping() async {
    await connect();
    final WebSocket? socket = _socket;
    if (socket == null) {
      throw const SukoonDuetWsException('مش متصل بأوضة الدويتو');
    }
    final int id = _nextPingId++;
    final double t0 = _nowMs();
    final Completer<SukoonClockPingSample> completer =
        Completer<SukoonClockPingSample>();
    _pendingPings[id] = completer;
    _pingSentAtMs[id] = t0;
    socket.add(
      jsonEncode(<String, Object?>{'type': 'ping', 'id': id, 't0': t0}),
    );
    try {
      return await completer.future.timeout(pingTimeout);
    } on TimeoutException {
      _pendingPings.remove(id);
      _pingSentAtMs.remove(id);
      throw SukoonDuetWsException(
        'السيرفر ما ردش على قياس الساعة في ${pingTimeout.inSeconds} ثواني',
      );
    }
  }

  @override
  Future<void> sendStartCue(SukoonDuetStartCue cue) async {
    await connect();
    final WebSocket? socket = _socket;
    if (socket == null) {
      throw const SukoonDuetWsException('مش متصل بأوضة الدويتو');
    }
    socket.add(jsonEncode(encodeStartCue(cue)));
  }

  /// Convenience: run [rounds] pings through the v28 estimator.
  Future<SukoonClockSyncEstimate> syncClock({int rounds = 8}) =>
      SukoonDuetClockSync(transport: this).sync(rounds: rounds);

  @override
  Future<void> close() async {
    _closedByUser = true;
    _reconnectTimer?.cancel();
    await _subscription?.cancel();
    _subscription = null;
    await _socket?.close();
    _socket = null;
    _setState(SukoonDuetWsState.closed);
    await _stateController.close();
    await _cueController.close();
  }

  /// Wire form of a start cue (shared with the room server).
  static Map<String, Object?> encodeStartCue(SukoonDuetStartCue cue) =>
      <String, Object?>{
        'type': 'start_cue',
        'cueId': cue.cueId,
        'startAtServerMs': cue.startAtServerMs,
        'countInBeats': cue.countInBeats,
        'bpm': cue.bpm,
      };

  /// Parses a start cue frame; null on anything malformed.
  static SukoonDuetStartCue? decodeStartCue(Map<String, Object?> json) {
    final Object? cueId = json['cueId'];
    final Object? startAt = json['startAtServerMs'];
    if (cueId is! String || startAt is! num) return null;
    return SukoonDuetStartCue(
      cueId: cueId,
      startAtServerMs: startAt.toDouble(),
      countInBeats: (json['countInBeats'] as num?)?.toInt() ?? 4,
      bpm: (json['bpm'] as num?)?.toDouble() ?? 90,
    );
  }
}

/// Reference room server: answers pings with its own clock and
/// rebroadcasts start cues to every other client.
///
/// For tests and same-network rehearsals. It has NO auth and NO
/// TLS — for a public deployment, re-implement the three-message
/// protocol behind your own wss:// endpoint (the client does not
/// care who answers, only that t1/t2 are one consistent clock).
class SukoonDuetWsRoomServer {
  SukoonDuetWsRoomServer({double Function()? nowMs})
    : _nowMs = nowMs ?? (() => DateTime.now().microsecondsSinceEpoch / 1000.0);

  final double Function() _nowMs;
  HttpServer? _server;
  final Set<WebSocket> _clients = <WebSocket>{};

  int get clientCount => _clients.length;
  int? get port => _server?.port;
  Uri get uri => Uri.parse('ws://127.0.0.1:${_server!.port}/duet');

  /// Binds loopback by default; pass [address] to expose on LAN
  /// (rehearsal only — see the no-auth warning above).
  Future<void> start({InternetAddress? address, int port = 0}) async {
    final HttpServer server = await HttpServer.bind(
      address ?? InternetAddress.loopbackIPv4,
      port,
    );
    _server = server;
    server.listen((HttpRequest request) async {
      if (!WebSocketTransformer.isUpgradeRequest(request)) {
        request.response
          ..statusCode = HttpStatus.upgradeRequired
          ..write('Sukoon duet room: WebSocket only')
          ..close();
        return;
      }
      final WebSocket socket = await WebSocketTransformer.upgrade(request);
      _clients.add(socket);
      socket.listen(
        (dynamic message) => _onClientMessage(socket, message),
        onDone: () => _clients.remove(socket),
        onError: (Object _) => _clients.remove(socket),
        cancelOnError: true,
      );
    });
  }

  void _onClientMessage(WebSocket from, dynamic message) {
    if (message is! String) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(message);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, Object?>) return;
    switch (decoded['type']) {
      case 'ping':
        final double t1 = _nowMs();
        from.add(
          jsonEncode(<String, Object?>{
            'type': 'pong',
            'id': decoded['id'],
            't0': decoded['t0'],
            't1': t1,
            't2': _nowMs(),
          }),
        );
      case 'start_cue':
        // Rebroadcast verbatim to everyone else in the room.
        for (final WebSocket client in _clients) {
          if (!identical(client, from)) client.add(message);
        }
    }
  }

  Future<void> close() async {
    for (final WebSocket client in _clients.toList()) {
      await client.close();
    }
    _clients.clear();
    await _server?.close(force: true);
    _server = null;
  }
}
