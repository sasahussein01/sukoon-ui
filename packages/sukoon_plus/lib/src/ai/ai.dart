// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// مزوّدو الذكاء الاصطناعي — عملاء بثّ (streaming) خفيفة بـ http فقط:
// OpenAI وAnthropic وGemini، مع تحليل SSE، ووضع تجريبي حتمي بالعربية
// بدون أي مفتاح. المفاتيح لا تُكتب في الكود أبدًا: تأتي من كولباك أو
// من مخزن آمن يوفّره التطبيق المضيف.
// AI providers — lightweight streaming chat clients over plain `http`
// for OpenAI, Anthropic and Gemini, with SSE parsing and a
// deterministic Arabic mock mode that needs no key at all. Keys are
// never hardcoded: they come from a callback or a secure store the
// host app provides (see README for flutter_secure_storage wiring).

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../common/guarded.dart';

/// مزوّد الذكاء الاصطناعي.
enum SukoonAiProvider {
  openAi('OpenAI', 'أوبن إيه آي'),
  anthropic('Anthropic', 'أنثروبيك'),
  gemini('Gemini', 'جيميني');

  const SukoonAiProvider(this.nameEn, this.nameAr);

  final String nameEn;
  final String nameAr;

  /// اسم متغير البيئة/المفتاح في المخزن الآمن (توثيقي فقط).
  String get keyName => switch (this) {
    SukoonAiProvider.openAi => 'OPENAI_API_KEY',
    SukoonAiProvider.anthropic => 'ANTHROPIC_API_KEY',
    SukoonAiProvider.gemini => 'GEMINI_API_KEY',
  };
}

/// نموذج ذكاء اصطناعي قابل للاختيار. القوائم الافتراضية قابلة
/// للاستبدال بالكامل — تحقّق من أسماء النماذج الحالية لدى المزوّد.
/// A selectable AI model. Default lists are fully replaceable; verify
/// current model ids with the provider before shipping.
class SukoonAiModel {
  const SukoonAiModel({
    required this.id,
    required this.labelAr,
    this.contextTokens,
    this.supportsVision = false,
  });

  final String id;
  final String labelAr;
  final int? contextTokens;
  final bool supportsVision;
}

/// نماذج افتراضية لكل مزوّد (قابلة للتجاوز في الإعدادات).
abstract final class SukoonAiModels {
  static const List<SukoonAiModel> openAi = <SukoonAiModel>[
    SukoonAiModel(
      id: 'gpt-4o',
      labelAr: 'GPT-4o — متوازن',
      supportsVision: true,
    ),
    SukoonAiModel(
      id: 'gpt-4o-mini',
      labelAr: 'GPT-4o mini — سريع واقتصادي',
      supportsVision: true,
    ),
    SukoonAiModel(id: 'o4-mini', labelAr: 'o4-mini — استدلال'),
  ];

  static const List<SukoonAiModel> anthropic = <SukoonAiModel>[
    SukoonAiModel(
      id: 'claude-sonnet-4-5',
      labelAr: 'Claude Sonnet — متوازن',
      supportsVision: true,
    ),
    SukoonAiModel(
      id: 'claude-haiku-4-5',
      labelAr: 'Claude Haiku — سريع',
      supportsVision: true,
    ),
    SukoonAiModel(
      id: 'claude-opus-4-5',
      labelAr: 'Claude Opus — الأقوى',
      supportsVision: true,
    ),
  ];

  static const List<SukoonAiModel> gemini = <SukoonAiModel>[
    SukoonAiModel(
      id: 'gemini-2.5-flash',
      labelAr: 'Gemini Flash — سريع',
      supportsVision: true,
    ),
    SukoonAiModel(
      id: 'gemini-2.5-pro',
      labelAr: 'Gemini Pro — الأقوى',
      supportsVision: true,
    ),
  ];

  static List<SukoonAiModel> forProvider(SukoonAiProvider provider) =>
      switch (provider) {
        SukoonAiProvider.openAi => openAi,
        SukoonAiProvider.anthropic => anthropic,
        SukoonAiProvider.gemini => gemini,
      };

  static SukoonAiModel defaultFor(SukoonAiProvider provider) =>
      forProvider(provider).first;
}

/// دور الرسالة في المحادثة.
enum SukoonAiRole { system, user, assistant }

/// رسالة محادثة واحدة.
class SukoonAiMessage {
  const SukoonAiMessage({required this.role, required this.text});

  const SukoonAiMessage.user(this.text) : role = SukoonAiRole.user;
  const SukoonAiMessage.assistant(this.text) : role = SukoonAiRole.assistant;
  const SukoonAiMessage.system(this.text) : role = SukoonAiRole.system;

  final SukoonAiRole role;
  final String text;
}

/// قطعة بثّ واحدة من الرد.
class SukoonAiChunk {
  const SukoonAiChunk({
    required this.textDelta,
    this.isFinal = false,
    this.finishReason,
    this.isMock = false,
  });

  /// النص الجديد في هذه القطعة (يُضاف لما قبله).
  final String textDelta;
  final bool isFinal;
  final String? finishReason;

  /// هل جاءت من الوضع التجريبي؟
  final bool isMock;
}

/// مصدر مفتاح API: كولباك يقرأ من مخزن آمن/خادم وسيط. لا تُمرّر
/// مفتاحًا مكتوبًا في الكود — خاصة في تطبيق منشور.
/// API key source: a callback reading from secure storage or your own
/// backend proxy. Never pass a hardcoded key in a shipped app.
typedef SukoonAiKeyProvider = Future<String?> Function(
  SukoonAiProvider provider,
);

/// مخزن مفاتيح مجرّد — نفّذه فوق flutter_secure_storage أو sukoon_store.
/// Abstract key store; implement it over flutter_secure_storage or the
/// sukoon_store vault (wiring in README).
abstract interface class SukoonAiKeyStore {
  Future<String?> read(SukoonAiProvider provider);
  Future<void> write(SukoonAiProvider provider, String key);
  Future<void> delete(SukoonAiProvider provider);
}

/// مخزن مفاتيح في الذاكرة — للتجربة والاختبارات فقط، لا للإنتاج.
/// In-memory key store, for demos/tests only.
class SukoonAiMemoryKeyStore implements SukoonAiKeyStore {
  final Map<SukoonAiProvider, String> _keys = <SukoonAiProvider, String>{};

  @override
  Future<String?> read(SukoonAiProvider provider) async => _keys[provider];

  @override
  Future<void> write(SukoonAiProvider provider, String key) async {
    _keys[provider] = key;
  }

  @override
  Future<void> delete(SukoonAiProvider provider) async {
    _keys.remove(provider);
  }

  /// كولباك جاهز لتمريره إلى [SukoonAiConfig.keyProvider].
  SukoonAiKeyProvider get provider => read;
}

/// إعدادات عميل الذكاء الاصطناعي. الافتراضي: تجريبي بدون مفتاح.
/// AI client config. Default: mock, no key needed.
class SukoonAiConfig {
  const SukoonAiConfig({
    this.mode = SukoonPlusMode.mock,
    this.keyProvider,
    this.models,
    this.systemPromptAr = 'أنت مساعد سكون، ردّ بالعربية بهدوء ووضوح.',
    this.temperature = 0.7,
    this.maxTokens = 1024,
    this.mockChunkDelay = const Duration(milliseconds: 35),
    this.baseUrlOverride,
  });

  final SukoonPlusMode mode;
  final SukoonAiKeyProvider? keyProvider;

  /// تجاوز قوائم النماذج الافتراضية لكل مزوّد.
  final Map<SukoonAiProvider, List<SukoonAiModel>>? models;
  final String systemPromptAr;
  final double temperature;
  final int maxTokens;

  /// تأخير قطع الرد التجريبي (صفر في الاختبارات).
  final Duration mockChunkDelay;

  /// عنوان خادم وسيط خاص بك بدل عنوان المزوّد (موصى به للإنتاج).
  final String? baseUrlOverride;

  List<SukoonAiModel> modelsFor(SukoonAiProvider provider) =>
      models?[provider] ?? SukoonAiModels.forProvider(provider);
}

// ---------------------------------------------------------------------------
// SSE parsing
// ---------------------------------------------------------------------------

/// حدث Server-Sent Events واحد.
class SukoonSseEvent {
  const SukoonSseEvent({this.event, required this.data});

  final String? event;
  final String data;

  bool get isDone => data.trim() == '[DONE]';

  /// فكّ JSON بأمان؛ يعيد null عند أي خطأ.
  Map<String, dynamic>? get json {
    try {
      final Object? decoded = jsonDecode(data);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}

/// محلّل SSE نقي: أسطر `event:` و`data:` متعددة، فواصل فارغة،
/// تعليقات `:`، ونهايات CRLF. قابل للاختبار بدون شبكة.
/// Pure SSE parser: multi-line data, comments, CRLF. Network-free.
abstract final class SukoonSseParser {
  /// تحليل نص كامل إلى أحداث.
  static List<SukoonSseEvent> parse(String text) {
    final List<SukoonSseEvent> events = <SukoonSseEvent>[];
    String? eventName;
    final List<String> dataLines = <String>[];

    void flush() {
      if (dataLines.isEmpty && eventName == null) return;
      events.add(SukoonSseEvent(event: eventName, data: dataLines.join('\n')));
      eventName = null;
      dataLines.clear();
    }

    for (final String rawLine in text.split('\n')) {
      final String line = rawLine.endsWith('\r')
          ? rawLine.substring(0, rawLine.length - 1)
          : rawLine;
      if (line.isEmpty) {
        flush();
      } else if (line.startsWith(':')) {
        continue; // تعليق/نبضة
      } else if (line.startsWith('event:')) {
        eventName = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        dataLines.add(line.substring(5).trimLeft());
      }
      // أسطر أخرى (id:/retry:) تُتجاهل عمدًا.
    }
    flush();
    return events;
  }

  /// تحليل بثّ بايتات (UTF-8) إلى أحداث فور اكتمال كل حدث.
  static Stream<SukoonSseEvent> parseStream(Stream<List<int>> bytes) async* {
    String buffer = '';
    await for (final String chunk in bytes.transform(utf8.decoder)) {
      buffer += chunk;
      int split;
      while ((split = _eventBoundary(buffer)) >= 0) {
        final String block = buffer.substring(0, split);
        buffer = buffer
            .substring(split)
            .replaceFirst(RegExp(r'^\r?\n\r?\n'), '');
        yield* Stream<SukoonSseEvent>.fromIterable(parse(block));
      }
    }
    if (buffer.trim().isNotEmpty) {
      yield* Stream<SukoonSseEvent>.fromIterable(parse(buffer));
    }
  }

  static int _eventBoundary(String buffer) {
    final int lf = buffer.indexOf('\n\n');
    final int crlf = buffer.indexOf('\r\n\r\n');
    if (lf < 0) return crlf;
    if (crlf < 0) return lf;
    return lf < crlf ? lf : crlf;
  }
}

/// استخراج نص القطعة من حدث SSE حسب المزوّد. يعيد null لما ليس نصًا
/// (بداية/نهاية/نبضات) — نقي وقابل للاختبار بفيكستشرز.
/// Extracts the text delta from one SSE event per provider; null for
/// non-text events. Pure and fixture-testable.
String? sukoonAiDeltaText(SukoonAiProvider provider, SukoonSseEvent event) {
  if (event.isDone) return null;
  final Map<String, dynamic>? json = event.json;
  if (json == null) return null;
  return switch (provider) {
    SukoonAiProvider.openAi => _openAiDelta(json),
    SukoonAiProvider.anthropic => _anthropicDelta(json),
    SukoonAiProvider.gemini => _geminiDelta(json),
  };
}

String? _openAiDelta(Map<String, dynamic> json) {
  final Object? choices = json['choices'];
  if (choices is! List || choices.isEmpty) return null;
  final Object? first = choices.first;
  if (first is! Map) return null;
  final Object? delta = first['delta'];
  if (delta is Map && delta['content'] is String) {
    return delta['content'] as String;
  }
  return null;
}

String? _anthropicDelta(Map<String, dynamic> json) {
  if (json['type'] != 'content_block_delta') return null;
  final Object? delta = json['delta'];
  if (delta is Map && delta['type'] == 'text_delta') {
    return delta['text'] as String?;
  }
  return null;
}

String? _geminiDelta(Map<String, dynamic> json) {
  final Object? candidates = json['candidates'];
  if (candidates is! List || candidates.isEmpty) return null;
  final Object? first = candidates.first;
  if (first is! Map) return null;
  final Object? content = first['content'];
  if (content is! Map) return null;
  final Object? parts = content['parts'];
  if (parts is! List) return null;
  final StringBuffer out = StringBuffer();
  for (final Object? part in parts) {
    if (part is Map && part['text'] is String) out.write(part['text']);
  }
  return out.isEmpty ? null : out.toString();
}

// ---------------------------------------------------------------------------
// Request builders (pure)
// ---------------------------------------------------------------------------

/// طلب HTTP جاهز للإرسال (يُبنى بنقاء ويُختبر بدون شبكة).
class SukoonAiHttpRequest {
  const SukoonAiHttpRequest({
    required this.url,
    required this.headers,
    required this.body,
  });

  final Uri url;
  final Map<String, String> headers;
  final Map<String, dynamic> body;
}

/// بناء طلبات المزوّدين الثلاثة بنقاء.
/// Pure request builders for the three providers.
abstract final class SukoonAiRequests {
  static SukoonAiHttpRequest build({
    required SukoonAiProvider provider,
    required String modelId,
    required List<SukoonAiMessage> messages,
    required String apiKey,
    String? systemPromptAr,
    double temperature = 0.7,
    int maxTokens = 1024,
    String? baseUrlOverride,
  }) => switch (provider) {
    SukoonAiProvider.openAi => _openAi(
      modelId,
      messages,
      apiKey,
      systemPromptAr,
      temperature,
      maxTokens,
      baseUrlOverride,
    ),
    SukoonAiProvider.anthropic => _anthropic(
      modelId,
      messages,
      apiKey,
      systemPromptAr,
      temperature,
      maxTokens,
      baseUrlOverride,
    ),
    SukoonAiProvider.gemini => _gemini(
      modelId,
      messages,
      apiKey,
      systemPromptAr,
      temperature,
      maxTokens,
      baseUrlOverride,
    ),
  };

  static String _systemOf(List<SukoonAiMessage> messages, String? fallback) {
    final Iterable<String> systems = messages
        .where((SukoonAiMessage m) => m.role == SukoonAiRole.system)
        .map((SukoonAiMessage m) => m.text);
    if (systems.isNotEmpty) return systems.join('\n');
    return fallback ?? '';
  }

  static SukoonAiHttpRequest _openAi(
    String modelId,
    List<SukoonAiMessage> messages,
    String apiKey,
    String? systemPromptAr,
    double temperature,
    int maxTokens,
    String? baseUrlOverride,
  ) {
    final String system = _systemOf(messages, systemPromptAr);
    return SukoonAiHttpRequest(
      url: Uri.parse(
        '${baseUrlOverride ?? 'https://api.openai.com/v1'}/chat/completions',
      ),
      headers: <String, String>{
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: <String, dynamic>{
        'model': modelId,
        'stream': true,
        'temperature': temperature,
        'max_tokens': maxTokens,
        'messages': <Map<String, String>>[
          if (system.isNotEmpty)
            <String, String>{'role': 'system', 'content': system},
          for (final SukoonAiMessage m in messages)
            if (m.role != SukoonAiRole.system)
              <String, String>{'role': m.role.name, 'content': m.text},
        ],
      },
    );
  }

  static SukoonAiHttpRequest _anthropic(
    String modelId,
    List<SukoonAiMessage> messages,
    String apiKey,
    String? systemPromptAr,
    double temperature,
    int maxTokens,
    String? baseUrlOverride,
  ) {
    final String system = _systemOf(messages, systemPromptAr);
    return SukoonAiHttpRequest(
      url: Uri.parse(
        '${baseUrlOverride ?? 'https://api.anthropic.com/v1'}/messages',
      ),
      headers: <String, String>{
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
        'Content-Type': 'application/json',
      },
      body: <String, dynamic>{
        'model': modelId,
        'stream': true,
        'temperature': temperature,
        'max_tokens': maxTokens,
        if (system.isNotEmpty) 'system': system,
        'messages': <Map<String, String>>[
          for (final SukoonAiMessage m in messages)
            if (m.role != SukoonAiRole.system)
              <String, String>{'role': m.role.name, 'content': m.text},
        ],
      },
    );
  }

  static SukoonAiHttpRequest _gemini(
    String modelId,
    List<SukoonAiMessage> messages,
    String apiKey,
    String? systemPromptAr,
    double temperature,
    int maxTokens,
    String? baseUrlOverride,
  ) {
    final String system = _systemOf(messages, systemPromptAr);
    final String base =
        baseUrlOverride ?? 'https://generativelanguage.googleapis.com/v1beta';
    return SukoonAiHttpRequest(
      url: Uri.parse('$base/models/$modelId:streamGenerateContent?alt=sse'),
      headers: <String, String>{
        'x-goog-api-key': apiKey,
        'Content-Type': 'application/json',
      },
      body: <String, dynamic>{
        if (system.isNotEmpty)
          'systemInstruction': <String, dynamic>{
            'parts': <Map<String, String>>[
              <String, String>{'text': system},
            ],
          },
        'generationConfig': <String, dynamic>{
          'temperature': temperature,
          'maxOutputTokens': maxTokens,
        },
        'contents': <Map<String, dynamic>>[
          for (final SukoonAiMessage m in messages)
            if (m.role != SukoonAiRole.system)
              <String, dynamic>{
                'role': m.role == SukoonAiRole.assistant ? 'model' : 'user',
                'parts': <Map<String, String>>[
                  <String, String>{'text': m.text},
                ],
              },
        ],
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Client
// ---------------------------------------------------------------------------

/// عميل محادثة بثّي موحّد للمزوّدين الثلاثة + وضع تجريبي حتمي.
/// Unified streaming chat client for the three providers, plus a
/// deterministic mock. Without a key (or in mock mode) it streams a
/// calm Arabic demo reply instead of failing.
class SukoonAiClient {
  SukoonAiClient({this.config = const SukoonAiConfig(), http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  final SukoonAiConfig config;
  final http.Client _client;
  final bool _ownsClient;

  /// هل سيعمل فعليًا أم تجريبيًا لهذا المزوّد؟
  Future<SukoonPlusStatus> statusFor(SukoonAiProvider provider) async {
    if (config.mode == SukoonPlusMode.mock) {
      return SukoonPlusStatus.mockReady;
    }
    final String? key = await _keyFor(provider);
    return (key == null || key.isEmpty)
        ? SukoonPlusStatus.needsConfig
        : SukoonPlusStatus.ready;
  }

  Future<String?> _keyFor(SukoonAiProvider provider) async {
    try {
      return await config.keyProvider?.call(provider);
    } catch (_) {
      return null;
    }
  }

  /// بثّ الرد قطعة قطعة. لا يرمي أبدًا: عند غياب المفتاح أو خطأ الشبكة
  /// يبثّ ردًا تجريبيًا عربيًا (مع `isMock: true`) بدل الانهيار.
  /// Streams the reply chunk by chunk. Never throws: a missing key or
  /// a network failure streams the Arabic mock reply (flagged isMock).
  Stream<SukoonAiChunk> streamChat({
    required SukoonAiProvider provider,
    required String modelId,
    required List<SukoonAiMessage> messages,
  }) async* {
    if (config.mode == SukoonPlusMode.mock) {
      yield* _mockStream(provider, messages);
      return;
    }
    final String? key = await _keyFor(provider);
    if (key == null || key.isEmpty) {
      yield* _mockStream(provider, messages);
      return;
    }
    try {
      final SukoonAiHttpRequest spec = SukoonAiRequests.build(
        provider: provider,
        modelId: modelId,
        messages: messages,
        apiKey: key,
        systemPromptAr: config.systemPromptAr,
        temperature: config.temperature,
        maxTokens: config.maxTokens,
        baseUrlOverride: config.baseUrlOverride,
      );
      final http.Request request = http.Request('POST', spec.url)
        ..headers.addAll(spec.headers)
        ..body = jsonEncode(spec.body);
      final http.StreamedResponse response = await _client.send(request);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.stream.drain<void>();
        yield* _mockStream(provider, messages);
        return;
      }
      await for (final SukoonSseEvent event in SukoonSseParser.parseStream(
        response.stream,
      )) {
        if (event.isDone) break;
        final String? delta = sukoonAiDeltaText(provider, event);
        if (delta != null && delta.isNotEmpty) {
          yield SukoonAiChunk(textDelta: delta);
        }
      }
      yield const SukoonAiChunk(textDelta: '', isFinal: true);
    } catch (_) {
      yield* _mockStream(provider, messages);
    }
  }

  /// الرد التجريبي الحتمي: نفس المدخل يعطي نفس النص دائمًا.
  /// The deterministic mock reply text for a conversation.
  static String mockReplyText(
    SukoonAiProvider provider,
    List<SukoonAiMessage> messages,
  ) {
    final String lastUser =
        messages
            .where((SukoonAiMessage m) => m.role == SukoonAiRole.user)
            .map((SukoonAiMessage m) => m.text.trim())
            .lastOrNull ??
        '';
    final String topic = lastUser.isEmpty ? 'طلبك' : '«$lastUser»';
    return 'أهلًا بك في سكون. هذا ردّ تجريبي من ${provider.nameAr} '
        'عن $topic — وصّل مفتاح API من إعداداتك ليردّ النموذج الحقيقي '
        'مباشرة، وكل شيء آخر في الواجهة يعمل كما هو.';
  }

  Stream<SukoonAiChunk> _mockStream(
    SukoonAiProvider provider,
    List<SukoonAiMessage> messages,
  ) async* {
    final List<String> words = mockReplyText(provider, messages).split(' ');
    for (int i = 0; i < words.length; i++) {
      if (config.mockChunkDelay > Duration.zero) {
        await Future<void>.delayed(config.mockChunkDelay);
      }
      yield SukoonAiChunk(
        textDelta: i == 0 ? words[i] : ' ${words[i]}',
        isMock: true,
      );
    }
    yield const SukoonAiChunk(textDelta: '', isFinal: true, isMock: true);
  }

  /// تجميع البثّ كاملًا في نص واحد (مفيد للاختبارات والملخصات).
  Future<String> complete({
    required SukoonAiProvider provider,
    required String modelId,
    required List<SukoonAiMessage> messages,
  }) async {
    final StringBuffer out = StringBuffer();
    await for (final SukoonAiChunk chunk in streamChat(
      provider: provider,
      modelId: modelId,
      messages: messages,
    )) {
      out.write(chunk.textDelta);
    }
    return out.toString();
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
