// Sukoon Plus AI tests — SSE fixtures for the three providers, pure
// request builders, deterministic mock streaming, and a live-mode
// stream over a fake http client (no network, no keys).

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sukoon_plus/sukoon_plus.dart';

const String _openAiFixture = '''
data: {"id":"chatcmpl-1","choices":[{"delta":{"role":"assistant","content":""}}]}

data: {"id":"chatcmpl-1","choices":[{"delta":{"content":"أهلًا"}}]}

data: {"id":"chatcmpl-1","choices":[{"delta":{"content":" بك في سكون"}}]}

data: [DONE]
''';

const String _anthropicFixture = '''
event: message_start
data: {"type":"message_start","message":{"id":"msg_1"}}

event: content_block_delta
data: {"type":"content_block_delta","index":0,"delta":{"type":"text_delta","text":"مرحبًا"}}

event: content_block_delta
data: {"type":"content_block_delta","index":0,"delta":{"type":"text_delta","text":" بك"}}

event: message_stop
data: {"type":"message_stop"}
''';

const String _geminiFixture = '''
data: {"candidates":[{"content":{"parts":[{"text":"سلام"}],"role":"model"}}]}

data: {"candidates":[{"content":{"parts":[{"text":" عليكم"},{"text":" جميعًا"}],"role":"model"},"finishReason":"STOP"}]}
''';

String _joinDeltas(SukoonAiProvider provider, String fixture) {
  return SukoonSseParser.parse(fixture)
      .map((SukoonSseEvent e) => sukoonAiDeltaText(provider, e))
      .whereType<String>()
      .join();
}

void main() {
  group('SukoonSseParser', () {
    test('parses events, comments, CRLF and multi-line data', () {
      const String text =
          ': heartbeat\r\n'
          'event: ping\r\n'
          'data: {"a":\r\n'
          'data: 1}\r\n'
          '\r\n'
          'data: [DONE]\n\n';
      final List<SukoonSseEvent> events = SukoonSseParser.parse(text);
      expect(events.length, 2);
      expect(events.first.event, 'ping');
      expect(events.first.json, <String, dynamic>{'a': 1});
      expect(events.last.isDone, isTrue);
    });

    test('parseStream reassembles chunked bytes', () async {
      final List<int> bytes = utf8.encode(_openAiFixture);
      final Stream<List<int>> chunks = Stream<List<int>>.fromIterable(
        <List<int>>[bytes.sublist(0, 40), bytes.sublist(40)],
      );
      final List<SukoonSseEvent> events = await SukoonSseParser.parseStream(
        chunks,
      ).toList();
      expect(events.where((SukoonSseEvent e) => e.isDone).length, 1);
      expect(events.length, 4);
    });
  });

  group('provider delta extraction (fixtures)', () {
    test('OpenAI chat.completions chunks', () {
      expect(
        _joinDeltas(SukoonAiProvider.openAi, _openAiFixture),
        'أهلًا بك في سكون',
      );
    });

    test('Anthropic content_block_delta events', () {
      expect(
        _joinDeltas(SukoonAiProvider.anthropic, _anthropicFixture),
        'مرحبًا بك',
      );
    });

    test('Gemini streamGenerateContent parts', () {
      expect(
        _joinDeltas(SukoonAiProvider.gemini, _geminiFixture),
        'سلام عليكم جميعًا',
      );
    });

    test('garbage data yields null, never throws', () {
      const SukoonSseEvent bad = SukoonSseEvent(data: 'not json {');
      for (final SukoonAiProvider p in SukoonAiProvider.values) {
        expect(sukoonAiDeltaText(p, bad), isNull);
      }
    });
  });

  group('SukoonAiRequests builders', () {
    final List<SukoonAiMessage> messages = <SukoonAiMessage>[
      const SukoonAiMessage.system('كن هادئًا'),
      const SukoonAiMessage.user('مرحبًا'),
      const SukoonAiMessage.assistant('أهلًا'),
      const SukoonAiMessage.user('كيف الحال؟'),
    ];

    test('OpenAI: bearer auth, stream, system first', () {
      final SukoonAiHttpRequest req = SukoonAiRequests.build(
        provider: SukoonAiProvider.openAi,
        modelId: 'gpt-4o',
        messages: messages,
        apiKey: 'sk-test',
      );
      expect(req.url.toString(), 'https://api.openai.com/v1/chat/completions');
      expect(req.headers['Authorization'], 'Bearer sk-test');
      expect(req.body['stream'], isTrue);
      final List<dynamic> sent = req.body['messages'] as List<dynamic>;
      expect((sent.first as Map)['role'], 'system');
      expect(sent.length, 4);
    });

    test('Anthropic: x-api-key, version header, system separate', () {
      final SukoonAiHttpRequest req = SukoonAiRequests.build(
        provider: SukoonAiProvider.anthropic,
        modelId: 'claude-sonnet-4-5',
        messages: messages,
        apiKey: 'sk-ant-test',
      );
      expect(req.url.toString(), 'https://api.anthropic.com/v1/messages');
      expect(req.headers['x-api-key'], 'sk-ant-test');
      expect(req.headers['anthropic-version'], '2023-06-01');
      expect(req.body['system'], 'كن هادئًا');
      expect((req.body['messages'] as List<dynamic>).length, 3);
    });

    test('Gemini: alt=sse, model role, systemInstruction', () {
      final SukoonAiHttpRequest req = SukoonAiRequests.build(
        provider: SukoonAiProvider.gemini,
        modelId: 'gemini-2.5-flash',
        messages: messages,
        apiKey: 'AIza-test',
      );
      expect(req.url.toString(), contains(':streamGenerateContent?alt=sse'));
      expect(req.headers['x-goog-api-key'], 'AIza-test');
      expect(req.body.containsKey('systemInstruction'), isTrue);
      final List<dynamic> contents = req.body['contents'] as List<dynamic>;
      expect((contents[1] as Map)['role'], 'model');
    });
  });

  group('SukoonAiClient mock mode', () {
    test('streams a deterministic Arabic reply without a key', () async {
      final SukoonAiClient client = SukoonAiClient(
        config: const SukoonAiConfig(mockChunkDelay: Duration.zero),
      );
      final List<SukoonAiChunk> chunks = await client
          .streamChat(
            provider: SukoonAiProvider.anthropic,
            modelId: 'claude-sonnet-4-5',
            messages: const <SukoonAiMessage>[
              SukoonAiMessage.user('اكتب قصيدة'),
            ],
          )
          .toList();
      expect(chunks.length, greaterThan(5));
      expect(chunks.every((SukoonAiChunk c) => c.isMock), isTrue);
      expect(chunks.last.isFinal, isTrue);
      final String text = chunks.map((SukoonAiChunk c) => c.textDelta).join();
      expect(text, contains('أنثروبيك'));
      expect(text, contains('اكتب قصيدة'));
      // Deterministic: same input, same output.
      final String again = await client.complete(
        provider: SukoonAiProvider.anthropic,
        modelId: 'claude-sonnet-4-5',
        messages: const <SukoonAiMessage>[SukoonAiMessage.user('اكتب قصيدة')],
      );
      expect(again, text);
      client.dispose();
    });

    test('live mode without a key falls back to mock, never throws', () async {
      final SukoonAiClient client = SukoonAiClient(
        config: const SukoonAiConfig(
          mode: SukoonPlusMode.live,
          mockChunkDelay: Duration.zero,
        ),
      );
      expect(
        await client.statusFor(SukoonAiProvider.openAi),
        SukoonPlusStatus.needsConfig,
      );
      final String text = await client.complete(
        provider: SukoonAiProvider.openAi,
        modelId: 'gpt-4o',
        messages: const <SukoonAiMessage>[SukoonAiMessage.user('سلام')],
      );
      expect(text, contains('تجريبي'));
      client.dispose();
    });

    test('live mode streams through an injected http client', () async {
      final MockClient fake = MockClient.streaming((
        http.BaseRequest request,
        http.ByteStream body,
      ) async {
        expect(request.url.host, 'api.openai.com');
        expect(request.headers['Authorization'], 'Bearer sk-test');
        return http.StreamedResponse(
          Stream<List<int>>.value(utf8.encode(_openAiFixture)),
          200,
        );
      });
      final SukoonAiClient client = SukoonAiClient(
        config: SukoonAiConfig(
          mode: SukoonPlusMode.live,
          keyProvider: (SukoonAiProvider p) async => 'sk-test',
        ),
        client: fake,
      );
      final String text = await client.complete(
        provider: SukoonAiProvider.openAi,
        modelId: 'gpt-4o',
        messages: const <SukoonAiMessage>[SukoonAiMessage.user('سلام')],
      );
      expect(text, 'أهلًا بك في سكون');
      client.dispose();
    });

    test('HTTP error falls back to mock instead of throwing', () async {
      final MockClient fake = MockClient.streaming(
        (http.BaseRequest request, http.ByteStream body) async =>
            http.StreamedResponse(
              Stream<List<int>>.value(utf8.encode('{"error":"nope"}')),
              401,
            ),
      );
      final SukoonAiClient client = SukoonAiClient(
        config: SukoonAiConfig(
          mode: SukoonPlusMode.live,
          mockChunkDelay: Duration.zero,
          keyProvider: (SukoonAiProvider p) async => 'sk-bad',
        ),
        client: fake,
      );
      final String text = await client.complete(
        provider: SukoonAiProvider.openAi,
        modelId: 'gpt-4o',
        messages: const <SukoonAiMessage>[SukoonAiMessage.user('سلام')],
      );
      expect(text, contains('تجريبي'));
      client.dispose();
    });
  });

  group('key store + model lists', () {
    test('memory key store round-trips per provider', () async {
      final SukoonAiMemoryKeyStore store = SukoonAiMemoryKeyStore();
      expect(await store.read(SukoonAiProvider.gemini), isNull);
      await store.write(SukoonAiProvider.gemini, 'k1');
      expect(await store.provider(SukoonAiProvider.gemini), 'k1');
      await store.delete(SukoonAiProvider.gemini);
      expect(await store.read(SukoonAiProvider.gemini), isNull);
    });

    test('every provider has a default model', () {
      for (final SukoonAiProvider p in SukoonAiProvider.values) {
        expect(SukoonAiModels.forProvider(p), isNotEmpty);
        expect(SukoonAiModels.defaultFor(p).id, isNotEmpty);
      }
    });
  });
}
