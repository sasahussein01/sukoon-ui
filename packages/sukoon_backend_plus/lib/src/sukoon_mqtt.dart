// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// إم كيو تي تي بهوية سكون: نشر/اشتراك محمي مع إعادة اتصال تلقائية.
// MQTT (mqtt_client ^10.14): guarded publish/subscribe wrapper with
// auto-reconnect. Blank broker = demo loopback mode.

import 'dart:async';
import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart' as mqtt;
import 'package:mqtt_client/mqtt_server_client.dart' as mqtt_server;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'plus_core.dart';

/// جودة الخدمة — QoS levels with Arabic labels.
enum SukoonMqttQos {
  atMostOnce(0, 'مرة على الأكثر'),
  atLeastOnce(1, 'مرة على الأقل'),
  exactlyOnce(2, 'مرة واحدة بالضبط');

  const SukoonMqttQos(this.value, this.arabicLabel);
  final int value;
  final String arabicLabel;

  mqtt.MqttQos get _mqtt => switch (this) {
    SukoonMqttQos.atMostOnce => mqtt.MqttQos.atMostOnce,
    SukoonMqttQos.atLeastOnce => mqtt.MqttQos.atLeastOnce,
    SukoonMqttQos.exactlyOnce => mqtt.MqttQos.exactlyOnce,
  };
}

/// رسالة واردة — one inbound MQTT message (payload decoded as UTF-8).
@immutable
class SukoonMqttMessage {
  const SukoonMqttMessage({
    required this.topic,
    required this.payload,
    this.qos = SukoonMqttQos.atMostOnce,
    this.retained = false,
  });

  final String topic;
  final String payload;
  final SukoonMqttQos qos;
  final bool retained;

  /// Payload parsed as JSON when possible, else null.
  Map<String, dynamic>? get json {
    try {
      final Object? decoded = jsonDecode(payload);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }
}

/// MQTT topic filter match (`+` one level, `#` the rest). Pure.
bool sukoonMqttTopicMatches(String filter, String topic) {
  final List<String> f = filter.split('/');
  final List<String> t = topic.split('/');
  for (int i = 0; i < f.length; i++) {
    if (f[i] == '#') return true;
    if (i >= t.length) return false;
    if (f[i] != '+' && f[i] != t[i]) return false;
  }
  return f.length == t.length;
}

/// MQTT behind the Sukoon contract.
///
/// ```dart
/// final mqtt = SukoonMqtt.init(
///   broker: const String.fromEnvironment('MQTT_BROKER'),
///   port: 8883, secure: true,
///   username: user, password: pass,
/// );
/// await mqtt.connect();               // guarded, Arabic error on fail
/// mqtt.subscribe('sukoon/home/+/temp').listen((m) => print(m.payload));
/// mqtt.publish('sukoon/home/living/light', '{"on":true}');
/// ```
///
/// Demo mode: publish loops back to matching subscribers locally, so
/// IoT dashboards design-review without a broker. Note: this uses
/// `MqttServerClient` (TCP/TLS) — on web, front the broker with a
/// websocket listener and use mqtt_client's browser client directly
/// via [client] escape hatch patterns in the README.
class SukoonMqtt {
  SukoonMqtt._(this.state, this._client, this._username, this._password);

  factory SukoonMqtt.init({
    String broker = '',
    int port = 1883,
    bool secure = false,
    String clientId = '',
    String? username,
    String? password,
    int keepAliveSeconds = 30,
    bool autoReconnect = true,
  }) {
    if (sukoonPlusIsBlankConfig(broker)) {
      return SukoonMqtt._(
        const SukoonPlusState.demo(
          SukoonPlusService.mqtt,
          messageAr: 'وضع تجريبي: MQTT_BROKER غير مُعدّ، الرسائل محلية.',
        ),
        null,
        username,
        password,
      );
    }
    try {
      final String id = clientId.trim().isEmpty
          ? 'sukoon-${DateTime.now().millisecondsSinceEpoch}'
          : clientId.trim();
      final mqtt_server.MqttServerClient client =
          mqtt_server.MqttServerClient.withPort(broker.trim(), id, port)
            ..keepAlivePeriod = keepAliveSeconds
            ..autoReconnect = autoReconnect
            ..logging(on: false)
            ..connectionMessage = mqtt.MqttConnectMessage()
                .withClientIdentifier(id)
                .startClean();
      if (secure) client.secure = true;
      return SukoonMqtt._(
        const SukoonPlusState.live(SukoonPlusService.mqtt),
        client,
        username,
        password,
      );
    } catch (e) {
      return SukoonMqtt._(
        SukoonPlusState.failed(
          SukoonPlusService.mqtt,
          messageAr: sukoonPlusArabicError(message: '$e'),
          errorCode: 'init-failed',
        ),
        null,
        username,
        password,
      );
    }
  }

  factory SukoonMqtt.demo() => SukoonMqtt.init();

  final SukoonPlusState state;
  final mqtt_server.MqttServerClient? _client;
  final String? _username;
  final String? _password;

  final StreamController<SukoonMqttMessage> _demoMessages =
      StreamController<SukoonMqttMessage>.broadcast();
  final StreamController<bool> _connected = StreamController<bool>.broadcast();
  StreamSubscription<List<mqtt.MqttReceivedMessage<mqtt.MqttMessage>>>?
  _updatesSub;
  bool _isConnected = false;
  final Set<String> _subscriptions = <String>{};

  bool get isLive => state.isLive && _client != null;
  bool get isConnected => _isConnected;
  Stream<bool> get connectionChanges async* {
    yield _isConnected;
    yield* _connected.stream;
  }

  /// Raw SDK escape hatch (null in demo/failed).
  mqtt_server.MqttServerClient? get client => _client;

  void _setConnected(bool value) {
    _isConnected = value;
    if (!_connected.isClosed) _connected.add(value);
  }

  /// Connect (guarded). Throws [SukoonPlusException] (Arabic) when a
  /// live broker refuses; demo connects instantly.
  Future<void> connect() async {
    if (!isLive) {
      _setConnected(true);
      return;
    }
    final mqtt_server.MqttServerClient client = _client!;
    client.onConnected = () => _setConnected(true);
    client.onDisconnected = () => _setConnected(false);
    client.onAutoReconnected = () {
      _setConnected(true);
      for (final String topic in _subscriptions) {
        client.subscribe(topic, mqtt.MqttQos.atLeastOnce);
      }
    };
    try {
      final mqtt.MqttClientConnectionStatus? status = await client.connect(
        _username,
        _password,
      );
      if (status?.state != mqtt.MqttConnectionState.connected) {
        _setConnected(false);
        throw SukoonPlusException(
          messageAr: sukoonPlusArabicError(
            code: '${status?.returnCode}',
            message: 'mqtt connection refused',
          ),
          code: '${status?.returnCode}',
          service: SukoonPlusService.mqtt,
        );
      }
      _setConnected(true);
      _updatesSub ??= client.updates?.listen((
        List<mqtt.MqttReceivedMessage<mqtt.MqttMessage>> batch,
      ) {
        for (final mqtt.MqttReceivedMessage<mqtt.MqttMessage> item in batch) {
          final mqtt.MqttMessage message = item.payload;
          if (message is mqtt.MqttPublishMessage) {
            final String payload =
                mqtt.MqttPublishPayload.bytesToStringAsString(
                  message.payload.message,
                );
            if (!_demoMessages.isClosed) {
              _demoMessages.add(
                SukoonMqttMessage(
                  topic: item.topic,
                  payload: payload,
                  retained: message.header?.retain ?? false,
                ),
              );
            }
          }
        }
      });
    } on SukoonPlusException {
      rethrow;
    } catch (e) {
      _setConnected(false);
      throw SukoonPlusException(
        messageAr: sukoonPlusArabicError(message: '$e'),
        service: SukoonPlusService.mqtt,
        cause: e,
      );
    }
  }

  void disconnect() {
    if (isLive) _client!.disconnect();
    _setConnected(false);
  }

  /// Subscribe to a topic filter (`+`/`#` wildcards supported).
  /// Cancelling the last listener unsubscribes live topics.
  Stream<SukoonMqttMessage> subscribe(
    String topicFilter, {
    SukoonMqttQos qos = SukoonMqttQos.atLeastOnce,
  }) {
    if (isLive && _isConnected) {
      _subscriptions.add(topicFilter);
      _client!.subscribe(topicFilter, qos._mqtt);
    } else if (isLive) {
      _subscriptions.add(topicFilter);
    }
    return _demoMessages.stream.where(
      (SukoonMqttMessage m) => sukoonMqttTopicMatches(topicFilter, m.topic),
    );
  }

  void unsubscribe(String topicFilter) {
    _subscriptions.remove(topicFilter);
    if (isLive && _isConnected) _client!.unsubscribe(topicFilter);
  }

  /// Publish a UTF-8 [payload]. Demo loops back to local subscribers.
  void publish(
    String topic,
    String payload, {
    SukoonMqttQos qos = SukoonMqttQos.atLeastOnce,
    bool retain = false,
  }) {
    if (!isLive) {
      Future<void>.delayed(const Duration(milliseconds: 30), () {
        if (!_demoMessages.isClosed) {
          _demoMessages.add(
            SukoonMqttMessage(
              topic: topic,
              payload: payload,
              qos: qos,
              retained: retain,
            ),
          );
        }
      });
      return;
    }
    if (!_isConnected) {
      throw const SukoonPlusException(
        messageAr: 'لسه مش متصلين بالوسيط، جرّب بعد لحظة.',
        code: 'not-connected',
        service: SukoonPlusService.mqtt,
      );
    }
    final mqtt.MqttClientPayloadBuilder builder =
        mqtt.MqttClientPayloadBuilder()..addString(payload);
    _client!.publishMessage(topic, qos._mqtt, builder.payload!, retain: retain);
  }

  void dispose() {
    unawaited(_updatesSub?.cancel());
    disconnect();
    unawaited(_demoMessages.close());
    unawaited(_connected.close());
  }
}
