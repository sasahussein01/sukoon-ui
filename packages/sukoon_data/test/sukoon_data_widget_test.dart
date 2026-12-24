// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sukoon_data/sukoon_data.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class _FakeSink implements WebSocketSink {
  final List<Object?> sent = <Object?>[];
  final Completer<void> _done = Completer<void>();

  @override
  void add(Object? event) => sent.add(event);

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<dynamic> stream) async {
    await for (final dynamic event in stream) {
      sent.add(event);
    }
  }

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    if (!_done.isCompleted) _done.complete();
  }

  @override
  Future<void> get done => _done.future;
}

class _FakeChannel extends StreamChannelMixin<dynamic>
    implements WebSocketChannel {
  _FakeChannel({bool failReady = false}) {
    if (failReady) {
      _ready.completeError(StateError('handshake failed'));
    } else {
      _ready.complete();
    }
  }

  final StreamController<dynamic> incoming = StreamController<dynamic>();
  final _FakeSink fakeSink = _FakeSink();
  final Completer<void> _ready = Completer<void>();

  @override
  Stream<dynamic> get stream => incoming.stream;

  @override
  WebSocketSink get sink => fakeSink;

  @override
  String? get protocol => null;

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  Future<void> get ready => _ready.future;
}

void main() {
  group('SukoonLiveStream', () {
    test('reconnects after a failed handshake, then streams tokens', () async {
      // Created lazily by the factory so the failing `ready` future
      // is listened to immediately, like a real socket.
      final List<_FakeChannel> channels = <_FakeChannel>[];
      int created = 0;
      final SukoonLiveStream live = SukoonLiveStream(
        uri: Uri.parse('wss://example.com/live'),
        reconnectPolicy: const SukoonBackoffPolicy(
          initialDelay: Duration(milliseconds: 10),
          maxDelay: Duration(milliseconds: 10),
          jitter: 0,
        ),
        channelFactory: (Uri uri, {Iterable<String>? protocols}) {
          final _FakeChannel channel = _FakeChannel(failReady: created == 0);
          created++;
          channels.add(channel);
          return channel;
        },
      );

      final Future<String> firstToken = live.agentTokens.first;
      await live.connect();
      // First attempt failed; wait for the scheduled reconnect.
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(created, 2);
      expect(live.isConnected, isTrue);

      channels[1].incoming.add('{"type":"token","text":"مرحبًا"}');
      expect(await firstToken, 'مرحبًا');

      // Queued-while-offline flush + JSON send.
      live.sendJson(<String, dynamic>{'prompt': 'أهلًا'});
      expect(channels[1].fakeSink.sent.single, '{"prompt":"أهلًا"}');

      await live.close();
      expect(live.status, SukoonLiveStatus.closed);
    });

    test('streamAgent ends on the done frame', () async {
      final _FakeChannel channel = _FakeChannel();
      final SukoonLiveStream live = SukoonLiveStream(
        uri: Uri.parse('wss://example.com/agent'),
        channelFactory: (Uri uri, {Iterable<String>? protocols}) => channel,
      );

      final Future<List<String>> tokens = live.streamAgent(<String, dynamic>{
        'prompt': 'hi',
      }).toList();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      channel.incoming.add('{"type":"token","text":"أ"}');
      channel.incoming.add('{"type":"token","text":"ب"}');
      channel.incoming.add('{"type":"done"}');

      expect(await tokens, <String>['أ', 'ب']);
      await live.close();
    });
  });

  group('SukoonProviders', () {
    test('preset / theme mode / adaptive notifiers', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(sukoonPresetProvider), SukoonPreset.sukoon);
      container.read(sukoonPresetProvider.notifier).set(SukoonPreset.ocean);
      expect(container.read(sukoonPresetProvider), SukoonPreset.ocean);
      container.read(sukoonPresetProvider.notifier).cycle();
      expect(container.read(sukoonPresetProvider), SukoonPreset.sunset);

      container.read(sukoonThemeModeProvider.notifier).toggleDark();
      expect(container.read(sukoonThemeModeProvider), ThemeMode.dark);
      expect(container.read(sukoonIsDarkModeProvider), isTrue);

      container.read(sukoonAdaptiveProvider.notifier).setOneHandMode(true);
      expect(container.read(sukoonAdaptiveProvider).oneHandMode, isTrue);
      expect(
        container.read(sukoonAdaptiveControllerProvider).oneHandMode,
        isTrue,
      );

      // Derived themes follow the preset.
      expect(
        container.read(sukoonLightThemeProvider).colorScheme.primary,
        SukoonPreset.sunset.colorScheme(Brightness.light).primary,
      );
    });
  });

  group('widgets', () {
    testWidgets('SukoonMarkdown renders inside SukoonApp (RTL + code)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const SukoonApp(
          island: true,
          home: Scaffold(
            body: SingleChildScrollView(
              child: SukoonMarkdown(
                data:
                    '# عنوان\n\nنص **عريض** و [رابط](https://example.com)\n\n'
                    '- عنصر أول\n- عنصر ثانٍ\n\n'
                    '```dart\nvoid main() {}\n```\n\n'
                    '> اقتباس هادئ',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(SukoonMarkdown), findsOneWidget);
      expect(find.text('dart'), findsOneWidget); // code language label
      expect(find.text('void main() {}'), findsOneWidget);
    });

    testWidgets('router guard + pill shell + riverpod app end to end', (
      WidgetTester tester,
    ) async {
      bool signedIn = false;
      final ValueNotifier<bool> authTick = ValueNotifier<bool>(false);
      final GoRouter router = SukoonRouter.create(
        authGuard: SukoonAuthGuard(isAuthenticated: () => signedIn),
        refreshListenable: authTick,
        routes: <RouteBase>[
          SukoonRouter.shell(
            tabs: <SukoonShellTab>[
              SukoonShellTab(
                path: '/',
                label: 'الرئيسية',
                icon: Icons.home_rounded,
                builder: (BuildContext context, GoRouterState state) =>
                    const Scaffold(body: Center(child: Text('شاشة الرئيسية'))),
              ),
              SukoonShellTab(
                path: '/wallet',
                label: 'المحفظة',
                icon: Icons.wallet_rounded,
                builder: (BuildContext context, GoRouterState state) =>
                    const Scaffold(body: Center(child: Text('شاشة المحفظة'))),
              ),
            ],
          ),
          SukoonRouter.route(
            path: '/login',
            builder: (BuildContext context, GoRouterState state) =>
                const Scaffold(body: Center(child: Text('شاشة الدخول'))),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        SukoonProviders.scope(
          child: SukoonRiverpodApp(router: router, title: 'اختبار'),
        ),
      );
      await tester.pumpAndSettle();
      // Signed out: guard sent us to login.
      expect(find.text('شاشة الدخول'), findsOneWidget);

      signedIn = true;
      authTick.value = true;
      await tester.pumpAndSettle();
      // Signed in: back to home, pill nav visible.
      expect(find.text('شاشة الرئيسية'), findsOneWidget);
      expect(find.byType(SukoonFloatingPillNav), findsOneWidget);

      await tester.tap(find.byIcon(Icons.wallet_rounded));
      await tester.pumpAndSettle();
      expect(find.text('شاشة المحفظة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
