// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/status.dart' as ws_status;
import 'package:web_socket_channel/web_socket_channel.dart';

import 'sukoon_backoff.dart';
import 'sukoon_island_feedback.dart';

/// حالة الاتصال الحي — live-connection state.
enum SukoonLiveStatus {
  /// Never connected (or fully reset).
  idle,

  /// First connection attempt in flight.
  connecting,

  /// Socket open; messages flow.
  connected,

  /// Socket dropped; waiting out the backoff before retrying.
  reconnecting,

  /// Gave up (max attempts) or the server closed normally.
  disconnected,

  /// Closed on purpose via [SukoonLiveStream.close]; terminal.
  closed,
}

/// Arabic status line for the Island, per [SukoonLiveStatus]. Pure.
String sukoonLiveStatusArabic(SukoonLiveStatus status) => switch (status) {
  SukoonLiveStatus.idle => 'غير متصل',
  SukoonLiveStatus.connecting => 'جارٍ الاتصال…',
  SukoonLiveStatus.connected => 'تم الاتصال',
  SukoonLiveStatus.reconnecting => 'انقطع الاتصال، نحاول من جديد…',
  SukoonLiveStatus.disconnected => 'تعذّر الاتصال',
  SukoonLiveStatus.closed => 'أُغلق الاتصال',
};

/// One inbound frame, decoded as far as possible. [json] is the parsed
/// JSON value (usually a `Map<String, dynamic>`) or null for plain
/// text/binary frames; [text] is the raw text when there was any.
class SukoonLiveMessage {
  const SukoonLiveMessage({
    required this.raw,
    required this.receivedAt,
    this.json,
    this.text,
  });

  /// Exactly what arrived on the socket.
  final Object? raw;

  /// Parsed JSON, when the frame was JSON text.
  final Object? json;

  /// Raw text frame, when the frame was text.
  final String? text;

  final DateTime receivedAt;

  /// `json['type']` when the payload is a JSON object with one.
  String? get type {
    final Object? payload = json;
    if (payload is Map && payload['type'] is String) {
      return payload['type'] as String;
    }
    return null;
  }

  /// The payload as a JSON object, or null.
  Map<String, dynamic>? get map {
    final Object? payload = json;
    if (payload is Map<String, dynamic>) return payload;
    if (payload is Map) {
      return payload.map(
        (Object? k, Object? v) => MapEntry<String, dynamic>('$k', v),
      );
    }
    return null;
  }

  @override
  String toString() => 'SukoonLiveMessage(type: $type, text: $text)';
}

/// Decode one raw socket frame. Pure: JSON text becomes [SukoonLiveMessage.json],
/// other text stays in [SukoonLiveMessage.text], binary passes through.
SukoonLiveMessage sukoonDecodeLiveMessage(Object? raw, {DateTime? at}) {
  final DateTime receivedAt = at ?? DateTime.now();
  if (raw is String) {
    try {
      final Object? decoded = jsonDecode(raw);
      return SukoonLiveMessage(
        raw: raw,
        json: decoded,
        text: raw,
        receivedAt: receivedAt,
      );
    } catch (_) {
      return SukoonLiveMessage(raw: raw, text: raw, receivedAt: receivedAt);
    }
  }
  return SukoonLiveMessage(raw: raw, receivedAt: receivedAt);
}

/// Extract an agent/LLM token from a decoded payload, across the shapes
/// real servers send:
///
/// * `{"type":"token"|"delta"|"chunk","text"|"content"|"delta"|"token":"…"}`
/// * `{"delta":{"content"|"text":"…"}}` and OpenAI-style
///   `{"choices":[{"delta":{"content":"…"}}]}`
/// * a bare JSON string, or plain (non-JSON) text frames
///
/// Returns null when the frame carries no token (pings, tool events…).
/// Pure.
String? sukoonExtractAgentToken(SukoonLiveMessage message) {
  final Object? payload = message.json;
  if (payload is String) return payload.isEmpty ? null : payload;
  if (payload is Map) {
    final Object? type = payload['type'];
    final bool tokenType =
        type == null ||
        type == 'token' ||
        type == 'delta' ||
        type == 'chunk' ||
        type == 'text' ||
        type == 'content_block_delta';
    if (tokenType) {
      for (final String key in <String>['text', 'content', 'token']) {
        final Object? value = payload[key];
        if (value is String && value.isNotEmpty) return value;
      }
      final Object? delta = payload['delta'];
      if (delta is String && delta.isNotEmpty) return delta;
      if (delta is Map) {
        for (final String key in <String>['text', 'content']) {
          final Object? value = delta[key];
          if (value is String && value.isNotEmpty) return value;
        }
      }
    }
    final Object? choices = payload['choices'];
    if (choices is List && choices.isNotEmpty && choices.first is Map) {
      final Object? delta = (choices.first as Map)['delta'];
      if (delta is Map) {
        final Object? content = delta['content'] ?? delta['text'];
        if (content is String && content.isNotEmpty) return content;
      }
      final Object? text = (choices.first as Map)['text'];
      if (text is String && text.isNotEmpty) return text;
    }
    return null;
  }
  // Plain-text frame (not JSON): treat as a token, except the
  // OpenAI-style [DONE] sentinel.
  final String? text = message.text;
  if (text != null && text.isNotEmpty && text.trim() != '[DONE]') {
    return text;
  }
  return null;
}

/// Whether a frame marks the end of an agent turn:
/// `{"type":"done"|"complete"|"end"|"message_stop"}` or `[DONE]`. Pure.
bool sukoonIsAgentDone(SukoonLiveMessage message) {
  final String? type = message.type;
  if (type == 'done' ||
      type == 'complete' ||
      type == 'end' ||
      type == 'message_stop' ||
      type == 'finish') {
    return true;
  }
  return message.text?.trim() == '[DONE]';
}

/// Creates a channel for [uri]. Inject a custom factory to add headers
/// on IO platforms (`IOWebSocketChannel.connect(uri, headers: …)` from
/// `package:web_socket_channel/io.dart`) or a fake in tests.
typedef SukoonChannelFactory = WebSocketChannel Function(
  Uri uri, {
  Iterable<String>? protocols,
});

/// بث حي سكون — a reconnecting WebSocket with JSON messages, Island
/// status feedback and an agent-token streaming helper.
///
/// ```dart
/// final live = SukoonLiveStream(
///   uri: Uri.parse('wss://api.example.com/live'),
///   contextProvider: () => navigatorKey.currentContext,
///   showStatusOnIsland: true,
/// );
/// await live.connect();
/// live.jsonMessages.listen((json) => print(json));
/// // Agent chat: send a prompt, stream tokens until the done frame.
/// await for (final token in live.streamAgent({'prompt': 'مرحبًا'})) {
///   buffer.write(token);
/// }
/// ```
///
/// Reconnects use [SukoonBackoffPolicy.reconnect] (1s → 2s → … → 30s)
/// and reset after every successful connection. Sends while offline
/// are queued (bounded) and flushed on reconnect. Everything is
/// guarded: a dead socket, a throwing token provider or a missing
/// Island never crashes the caller.
class SukoonLiveStream {
  SukoonLiveStream({
    required this.uri,
    this.protocols,
    this.tokenProvider,
    this.tokenQueryParameter,
    this.reconnectPolicy = SukoonBackoffPolicy.reconnect,
    this.maxReconnectAttempts,
    this.reconnectOnNormalClose = false,
    this.heartbeatInterval,
    this.heartbeatMessage = const <String, dynamic>{'type': 'ping'},
    this.queueWhileOffline = true,
    this.maxQueuedMessages = 64,
    this.contextProvider,
    this.showStatusOnIsland = false,
    SukoonChannelFactory? channelFactory,
  }) : _channelFactory = channelFactory ?? _defaultFactory;

  static WebSocketChannel _defaultFactory(
    Uri uri, {
    Iterable<String>? protocols,
  }) => WebSocketChannel.connect(uri, protocols: protocols);

  /// Socket endpoint (`ws://` / `wss://`).
  final Uri uri;

  /// WebSocket subprotocols (also a common place to carry a token:
  /// `protocols: ['bearer', token]`).
  final Iterable<String>? protocols;

  /// Optional auth token. When [tokenQueryParameter] is also set, the
  /// token is appended as that query parameter on every (re)connect —
  /// convenient, but prefer a header/subprotocol where the server
  /// allows it, since URLs end up in logs.
  final FutureOr<String?> Function()? tokenProvider;
  final String? tokenQueryParameter;

  /// Pacing between reconnect attempts.
  final SukoonBackoffPolicy reconnectPolicy;

  /// Give up after this many consecutive failures; null retries
  /// forever (at the capped backoff delay).
  final int? maxReconnectAttempts;

  /// Also reconnect when the server closes cleanly (code 1000).
  final bool reconnectOnNormalClose;

  /// When set, [heartbeatMessage] is sent on this cadence while
  /// connected (keeps NATs/proxies from dropping idle sockets).
  final Duration? heartbeatInterval;
  final Object heartbeatMessage;

  /// Queue sends made while offline instead of dropping them.
  final bool queueWhileOffline;
  final int maxQueuedMessages;

  final SukoonContextProvider? contextProvider;

  /// Announce connect/reconnect/give-up on the Sukoon Island (Arabic).
  /// Off by default so background sockets stay silent.
  final bool showStatusOnIsland;

  final SukoonChannelFactory _channelFactory;

  final StreamController<SukoonLiveMessage> _messages =
      StreamController<SukoonLiveMessage>.broadcast();
  final StreamController<SukoonLiveStatus> _statuses =
      StreamController<SukoonLiveStatus>.broadcast();
  final List<Object> _queue = <Object>[];

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  SukoonLiveStatus _status = SukoonLiveStatus.idle;
  int _attempt = 0;
  bool _closed = false;
  bool _connecting = false;
  bool _reconnectScheduled = false;

  /// Current connection state.
  SukoonLiveStatus get status => _status;

  bool get isConnected => _status == SukoonLiveStatus.connected;

  /// Consecutive failed attempts since the last successful connection.
  int get reconnectAttempt => _attempt;

  /// Every inbound frame, decoded. Broadcast — listen anywhere.
  Stream<SukoonLiveMessage> get messages => _messages.stream;

  /// Only the JSON payloads of frames that carried JSON.
  Stream<Object?> get jsonMessages => _messages.stream
      .where((SukoonLiveMessage m) => m.json != null)
      .map((SukoonLiveMessage m) => m.json);

  /// Status changes (does not replay the current status; read
  /// [status] for that).
  Stream<SukoonLiveStatus> get statuses => _statuses.stream;

  /// Agent tokens extracted from the message flow (see
  /// [sukoonExtractAgentToken]). Runs until the stream closes.
  Stream<String> get agentTokens => _messages.stream
      .map(sukoonExtractAgentToken)
      .where((String? token) => token != null)
      .cast<String>();

  /// Cumulative agent text: each event is the full text so far.
  Stream<String> get agentText {
    final StringBuffer buffer = StringBuffer();
    return agentTokens.map((String token) {
      buffer.write(token);
      return buffer.toString();
    });
  }

  void _setStatus(SukoonLiveStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_statuses.isClosed) _statuses.add(next);
    if (!showStatusOnIsland) return;
    switch (next) {
      case SukoonLiveStatus.connected:
        SukoonIslandFeedback.success(
          contextProvider,
          sukoonLiveStatusArabic(next),
        );
      case SukoonLiveStatus.reconnecting:
        SukoonIslandFeedback.info(
          contextProvider,
          sukoonLiveStatusArabic(next),
        );
      case SukoonLiveStatus.disconnected:
        SukoonIslandFeedback.error(
          contextProvider,
          sukoonLiveStatusArabic(next),
          title: 'الاتصال الحي',
        );
      case SukoonLiveStatus.idle:
      case SukoonLiveStatus.connecting:
      case SukoonLiveStatus.closed:
        break;
    }
  }

  /// Connect (idempotent while connecting/connected). Completes when
  /// the first attempt settles; failures schedule a reconnect instead
  /// of throwing.
  Future<void> connect() async {
    if (_closed || _connecting || isConnected) return;
    _connecting = true;
    _setStatus(
      _attempt == 0
          ? SukoonLiveStatus.connecting
          : SukoonLiveStatus.reconnecting,
    );
    try {
      final Uri target = await _targetUri();
      final WebSocketChannel channel = _channelFactory(
        target,
        protocols: protocols,
      );
      _channel = channel;
      // Subscribe before awaiting `ready` so a failing handshake can
      // never surface as an unhandled stream error.
      _subscription = channel.stream.listen(
        (dynamic frame) {
          if (!_messages.isClosed) {
            _messages.add(sukoonDecodeLiveMessage(frame));
          }
        },
        onError: (Object _) => _handleDrop(channel),
        onDone: () => _handleDrop(channel),
        cancelOnError: true,
      );
      await channel.ready;
      if (_closed) {
        await channel.sink.close(ws_status.normalClosure);
        return;
      }
      _attempt = 0;
      _setStatus(SukoonLiveStatus.connected);
      _flushQueue();
      _startHeartbeat();
    } catch (_) {
      await _subscription?.cancel();
      _subscription = null;
      _channel = null;
      _scheduleReconnect();
    } finally {
      _connecting = false;
    }
  }

  Future<Uri> _targetUri() async {
    if (tokenProvider == null || tokenQueryParameter == null) return uri;
    try {
      final String? token = await tokenProvider!();
      if (token == null || token.isEmpty) return uri;
      return uri.replace(
        queryParameters: <String, String>{
          ...uri.queryParameters,
          tokenQueryParameter!: token,
        },
      );
    } catch (_) {
      return uri;
    }
  }

  void _handleDrop(WebSocketChannel channel) {
    if (_closed || !identical(_channel, channel)) return;
    _stopHeartbeat();
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
    final int? code = channel.closeCode;
    if (code == ws_status.normalClosure && !reconnectOnNormalClose) {
      _setStatus(SukoonLiveStatus.disconnected);
      return;
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_closed || _reconnectScheduled) return;
    _reconnectScheduled = true;
    _stopHeartbeat();
    if (maxReconnectAttempts != null && _attempt >= maxReconnectAttempts!) {
      _reconnectScheduled = false;
      _setStatus(SukoonLiveStatus.disconnected);
      return;
    }
    _setStatus(SukoonLiveStatus.reconnecting);
    final Duration delay = reconnectPolicy.delayFor(_attempt);
    _attempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      _reconnectScheduled = false;
      if (!_closed) connect();
    });
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    final Duration? interval = heartbeatInterval;
    if (interval == null) return;
    _heartbeatTimer = Timer.periodic(interval, (_) {
      if (isConnected) send(heartbeatMessage);
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void _flushQueue() {
    if (_queue.isEmpty) return;
    final List<Object> pending = List<Object>.of(_queue);
    _queue.clear();
    for (final Object message in pending) {
      send(message);
    }
  }

  /// Send a frame: maps/lists are JSON-encoded, strings go as-is,
  /// anything else is passed to the sink untouched. While offline the
  /// frame is queued (when [queueWhileOffline]) and flushed on
  /// reconnect. Returns whether it was sent or queued.
  bool send(Object message) {
    if (_closed) return false;
    final WebSocketChannel? channel = _channel;
    if (!isConnected || channel == null) {
      if (!queueWhileOffline) return false;
      if (_queue.length >= maxQueuedMessages) _queue.removeAt(0);
      _queue.add(message);
      return true;
    }
    try {
      channel.sink.add(
        message is Map || message is List ? jsonEncode(message) : message,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Send a JSON object frame.
  bool sendJson(Map<String, dynamic> message) => send(message);

  /// Send a plain-text frame.
  bool sendText(String message) => send(message);

  /// Agent turn helper: send [payload] (e.g. `{'prompt': '…'}`) and
  /// stream tokens until a done frame arrives (see
  /// [sukoonIsAgentDone]) or [timeout] elapses. Connects first when
  /// needed. Cancelling the subscription stops listening; the socket
  /// itself stays open for the next turn.
  Stream<String> streamAgent(
    Object payload, {
    Duration timeout = const Duration(minutes: 5),
  }) async* {
    if (!isConnected) await connect();
    // Subscribe before sending so no early token is missed.
    final StreamController<String> out = StreamController<String>();
    final StreamSubscription<SukoonLiveMessage> sub = messages.listen((
      SukoonLiveMessage message,
    ) {
      if (sukoonIsAgentDone(message)) {
        if (!out.isClosed) out.close();
        return;
      }
      final String? token = sukoonExtractAgentToken(message);
      if (token != null && !out.isClosed) out.add(token);
    });
    final Timer timer = Timer(timeout, () {
      if (!out.isClosed) out.close();
    });
    out.onCancel = () async {
      timer.cancel();
      await sub.cancel();
    };
    send(payload);
    yield* out.stream;
  }

  /// Close for good: no reconnects, queued frames dropped, streams
  /// completed. Safe to call more than once.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _reconnectTimer?.cancel();
    _stopHeartbeat();
    _queue.clear();
    await _subscription?.cancel();
    _subscription = null;
    final WebSocketChannel? channel = _channel;
    _channel = null;
    _setStatus(SukoonLiveStatus.closed);
    try {
      await channel?.sink.close(ws_status.normalClosure);
    } catch (_) {
      // Already gone — closing must stay graceful.
    }
    await _messages.close();
    await _statuses.close();
  }
}
