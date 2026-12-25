// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// سوكيت آي أو بهوية سكون: اتصال/إرسال/استماع مع إعادة اتصال هادئة.
// Socket.IO (socket_io_client ^3.1): connect/emit/listen wrapper with
// reconnect + connection-state stream. Blank URL = demo echo mode.

import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as sio;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'plus_core.dart';

/// حالة الاتصال — connection lifecycle, Arabic-labelled for UI chips.
enum SukoonSocketStatus {
  disconnected('غير متصل'),
  connecting('بيتصل…'),
  connected('متصل'),
  reconnecting('بيعاود الاتصال…'),
  failed('الاتصال فشل');

  const SukoonSocketStatus(this.arabicLabel);
  final String arabicLabel;
}

/// حدث وارد — one inbound event.
@immutable
class SukoonSocketEvent {
  const SukoonSocketEvent({required this.event, required this.data});
  final String event;
  final Object? data;

  Map<String, dynamic> get dataMap =>
      data is Map ? Map<String, dynamic>.from(data! as Map) : const {};
}

/// Socket.IO behind the Sukoon contract.
///
/// ```dart
/// final socket = SukoonSocketIo.init(
///   url: const String.fromEnvironment('SOCKET_URL'),
///   auth: {'token': token},
/// );
/// socket.status.listen((s) => print(s.arabicLabel));
/// socket.on('chat:message').listen((e) => addMessage(e.dataMap));
/// socket.emit('chat:send', {'text': 'أهلًا'});
/// ```
///
/// Reconnect is on by default (socket_io_client options wired for
/// you). Demo mode: [emit] echoes back on the same event name after a
/// short delay, so chat UIs work offline.
class SukoonSocketIo {
  SukoonSocketIo._(this.state, this._socket);

  factory SukoonSocketIo.init({
    String url = '',
    Map<String, dynamic> auth = const <String, dynamic>{},
    Map<String, String> extraHeaders = const <String, String>{},
    List<String> transports = const <String>['websocket'],
    int reconnectionAttempts = 8,
    Duration reconnectionDelay = const Duration(seconds: 1),
    bool autoConnect = true,
  }) {
    if (sukoonPlusIsBlankConfig(url)) {
      return SukoonSocketIo._(
        const SukoonPlusState.demo(
          SukoonPlusService.socketIo,
          messageAr: 'وضع تجريبي: SOCKET_URL غير مُعدّ، الصدى محلي.',
        ),
        null,
      );
    }
    final Uri? uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return SukoonSocketIo._(
        const SukoonPlusState.failed(
          SukoonPlusService.socketIo,
          messageAr: 'رابط Socket.IO غير صحيح، راجع SOCKET_URL.',
          errorCode: 'bad-url',
        ),
        null,
      );
    }
    try {
      sio.OptionBuilder options = sio.OptionBuilder()
          .setTransports(transports)
          .enableReconnection()
          .setReconnectionAttempts(reconnectionAttempts)
          .setReconnectionDelay(reconnectionDelay.inMilliseconds)
          .setReconnectionDelayMax(8000);
      if (auth.isNotEmpty) options = options.setAuth(auth);
      if (extraHeaders.isNotEmpty) {
        options = options.setExtraHeaders(extraHeaders);
      }
      if (!autoConnect) options = options.disableAutoConnect();
      final sio.Socket socket = sio.io(url.trim(), options.build());
      final SukoonSocketIo wrapper = SukoonSocketIo._(
        const SukoonPlusState.live(SukoonPlusService.socketIo),
        socket,
      );
      wrapper._wireStatus();
      return wrapper;
    } catch (e) {
      return SukoonSocketIo._(
        SukoonPlusState.failed(
          SukoonPlusService.socketIo,
          messageAr: sukoonPlusArabicError(message: '$e'),
          errorCode: 'init-failed',
        ),
        null,
      );
    }
  }

  factory SukoonSocketIo.demo() => SukoonSocketIo.init();

  final SukoonPlusState state;
  final sio.Socket? _socket;

  final StreamController<SukoonSocketStatus> _status =
      StreamController<SukoonSocketStatus>.broadcast();
  final StreamController<SukoonSocketEvent> _demoEvents =
      StreamController<SukoonSocketEvent>.broadcast();
  SukoonSocketStatus _current = SukoonSocketStatus.disconnected;

  bool get isLive => state.isLive && _socket != null;
  bool get isConnected =>
      isLive ? _socket!.connected : _current == SukoonSocketStatus.connected;
  SukoonSocketStatus get currentStatus => _current;

  /// Raw SDK escape hatch (null in demo/failed).
  sio.Socket? get socket => _socket;

  Stream<SukoonSocketStatus> get status async* {
    yield _current;
    yield* _status.stream;
  }

  void _setStatus(SukoonSocketStatus s) {
    _current = s;
    if (!_status.isClosed) _status.add(s);
  }

  void _wireStatus() {
    final sio.Socket s = _socket!;
    s.onConnect((_) => _setStatus(SukoonSocketStatus.connected));
    s.onDisconnect((_) => _setStatus(SukoonSocketStatus.disconnected));
    s.onConnectError((_) => _setStatus(SukoonSocketStatus.failed));
    s.onReconnectAttempt((_) => _setStatus(SukoonSocketStatus.reconnecting));
    s.onReconnect((_) => _setStatus(SukoonSocketStatus.connected));
    s.onReconnectFailed((_) => _setStatus(SukoonSocketStatus.failed));
    if (s.connected) _setStatus(SukoonSocketStatus.connected);
  }

  void connect() {
    if (!isLive) {
      _setStatus(SukoonSocketStatus.connecting);
      Future<void>.delayed(const Duration(milliseconds: 60), () {
        _setStatus(SukoonSocketStatus.connected);
      });
      return;
    }
    _setStatus(SukoonSocketStatus.connecting);
    _socket!.connect();
  }

  void disconnect() {
    if (isLive) _socket!.disconnect();
    _setStatus(SukoonSocketStatus.disconnected);
  }

  /// Emit [event] with [data]. Demo echoes it back on the same name.
  void emit(String event, [Object? data]) {
    if (!isLive) {
      Future<void>.delayed(const Duration(milliseconds: 80), () {
        if (!_demoEvents.isClosed) {
          _demoEvents.add(SukoonSocketEvent(event: event, data: data));
        }
      });
      return;
    }
    _socket!.emit(event, data);
  }

  /// Emit and await the server ack (demo acks with the same payload).
  Future<Object?> emitWithAck(
    String event, [
    Object? data,
    Duration timeout = const Duration(seconds: 8),
  ]) {
    if (!isLive) {
      return Future<Object?>.delayed(
        const Duration(milliseconds: 80),
        () => data,
      );
    }
    final Completer<Object?> completer = Completer<Object?>();
    _socket!.emitWithAck(
      event,
      data,
      ack: (Object? ack) {
        if (!completer.isCompleted) completer.complete(ack);
      },
    );
    return completer.future.timeout(
      timeout,
      onTimeout: () => throw SukoonPlusException(
        messageAr: sukoonPlusArabicError(message: 'timeout'),
        code: 'ack-timeout',
        service: SukoonPlusService.socketIo,
      ),
    );
  }

  /// Listen to one [event] name as a stream. Cancelling the
  /// subscription removes the socket listener.
  Stream<SukoonSocketEvent> on(String event) {
    if (!isLive) {
      return _demoEvents.stream.where(
        (SukoonSocketEvent e) => e.event == event,
      );
    }
    late StreamController<SukoonSocketEvent> controller;
    void handler(Object? data) {
      if (!controller.isClosed) {
        controller.add(SukoonSocketEvent(event: event, data: data));
      }
    }

    controller = StreamController<SukoonSocketEvent>(
      onListen: () => _socket!.on(event, handler),
      onCancel: () => _socket!.off(event, handler),
    );
    return controller.stream;
  }

  void dispose() {
    _socket?.dispose();
    unawaited(_status.close());
    unawaited(_demoEvents.close());
  }
}

/// شريحة حالة اتصال صغيرة — tiny status chip for app bars.
class SukoonSocketStatusChip extends StatelessWidget {
  const SukoonSocketStatusChip({super.key, required this.socket});

  final SukoonSocketIo socket;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SukoonSocketStatus>(
      stream: socket.status,
      initialData: socket.currentStatus,
      builder: (BuildContext context, AsyncSnapshot<SukoonSocketStatus> snap) {
        final SukoonSocketStatus s =
            snap.data ?? SukoonSocketStatus.disconnected;
        final ColorScheme colors = context.colors;
        final bool ok = s == SukoonSocketStatus.connected;
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.sm,
            vertical: SukoonSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: ok
                ? colors.primaryContainer
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedDot(
                size: 7,
                color: ok ? colors.primary : colors.outline,
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Text(s.arabicLabel, style: context.textTheme.labelSmall),
            ],
          ),
        );
      },
    );
  }
}
