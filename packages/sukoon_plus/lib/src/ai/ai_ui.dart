// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// واجهة الذكاء الاصطناعي — بطاقة مزوّد، منتقي مزوّد/نموذج، ولوحة
// محادثة بثّية عربية تعمل تجريبيًا بدون مفتاح.
// AI UI — provider card, provider/model picker and a streaming Arabic
// chat panel that works in mock mode with no key.

import 'dart:async';

import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';
import 'ai.dart';

/// لون وأيقونة مميزة لكل مزوّد (هوية سكون، لا شعارات رسمية).
extension SukoonAiProviderStyle on SukoonAiProvider {
  IconData get icon => switch (this) {
    SukoonAiProvider.openAi => Icons.auto_awesome_rounded,
    SukoonAiProvider.anthropic => Icons.psychology_rounded,
    SukoonAiProvider.gemini => Icons.stars_rounded,
  };

  String get taglineAr => switch (this) {
    SukoonAiProvider.openAi => 'نماذج GPT للكتابة والبرمجة',
    SukoonAiProvider.anthropic => 'نماذج Claude للتحليل الطويل',
    SukoonAiProvider.gemini => 'نماذج Gemini متعددة الوسائط',
  };
}

/// بطاقة مزوّد ذكاء اصطناعي: الاسم، النماذج، الحالة، وزر اختيار.
/// AI provider card: name, models, status and a select action.
class SukoonAiProviderCard extends StatelessWidget {
  const SukoonAiProviderCard({
    super.key,
    required this.provider,
    this.status = SukoonPlusStatus.mockReady,
    this.selected = false,
    this.models,
    this.onSelect,
  });

  final SukoonAiProvider provider;
  final SukoonPlusStatus status;
  final bool selected;
  final List<SukoonAiModel>? models;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<SukoonAiModel> list =
        models ?? SukoonAiModels.forProvider(provider);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petalLarge,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(SukoonRadius.md),
                  ),
                  child: Icon(provider.icon, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        provider.nameAr,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        provider.taglineAr,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SukoonPlusStatusChip(status: status),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final SukoonAiModel model in list)
                  Chip(
                    label: Text(model.labelAr),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            if (onSelect != null) ...<Widget>[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: onSelect,
                child: Text(
                  selected ? 'المزوّد الحالي' : 'اختيار ${provider.nameAr}',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// منتقي المزوّد والنموذج معًا (شرائح عربية).
/// Combined provider + model picker (Arabic chips).
class SukoonAiProviderPicker extends StatelessWidget {
  const SukoonAiProviderPicker({
    super.key,
    required this.provider,
    required this.modelId,
    required this.onChanged,
    this.config = const SukoonAiConfig(),
  });

  final SukoonAiProvider provider;
  final String modelId;
  final void Function(SukoonAiProvider provider, String modelId) onChanged;
  final SukoonAiConfig config;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final SukoonAiProvider p in SukoonAiProvider.values)
                ChoiceChip(
                  avatar: Icon(p.icon, size: 16),
                  label: Text(p.nameAr),
                  selected: p == provider,
                  onSelected: (_) => onChanged(p, config.modelsFor(p).first.id),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final SukoonAiModel model in config.modelsFor(provider))
                ChoiceChip(
                  label: Text(model.labelAr),
                  selected: model.id == modelId,
                  onSelected: (_) => onChanged(provider, model.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// لوحة محادثة بثّية: إدخال عربي، فقاعات، وردّ يتدفق حرفًا حرفًا.
/// تعمل فورًا في الوضع التجريبي؛ وصّل [SukoonAiClient] حقيقيًا لاحقًا.
/// Streaming chat panel: Arabic input, bubbles, token-by-token reply.
/// Works instantly in mock mode; swap in a live client later.
class SukoonAiChatPanel extends StatefulWidget {
  const SukoonAiChatPanel({
    super.key,
    this.client,
    this.initialProvider = SukoonAiProvider.openAi,
    this.height = 420,
  });

  /// عميل خارجي اختياري؛ بدونه يُنشأ عميل تجريبي.
  final SukoonAiClient? client;
  final SukoonAiProvider initialProvider;
  final double height;

  @override
  State<SukoonAiChatPanel> createState() => _SukoonAiChatPanelState();
}

class _SukoonAiChatPanelState extends State<SukoonAiChatPanel> {
  late final SukoonAiClient _client = widget.client ?? SukoonAiClient();
  late SukoonAiProvider _provider = widget.initialProvider;
  late String _modelId = SukoonAiModels.defaultFor(_provider).id;
  final List<SukoonAiMessage> _messages = <SukoonAiMessage>[];
  final TextEditingController _input = TextEditingController();
  String _streaming = '';
  bool _busy = false;
  StreamSubscription<SukoonAiChunk>? _sub;

  @override
  void dispose() {
    _sub?.cancel();
    _input.dispose();
    if (widget.client == null) _client.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _messages.add(SukoonAiMessage.user(text));
      _input.clear();
      _busy = true;
      _streaming = '';
    });
    final StringBuffer buffer = StringBuffer();
    _sub = _client
        .streamChat(
          provider: _provider,
          modelId: _modelId,
          messages: List<SukoonAiMessage>.of(_messages),
        )
        .listen(
          (SukoonAiChunk chunk) {
            buffer.write(chunk.textDelta);
            if (mounted) setState(() => _streaming = buffer.toString());
          },
          onDone: () {
            if (!mounted) return;
            setState(() {
              _messages.add(SukoonAiMessage.assistant(buffer.toString()));
              _streaming = '';
              _busy = false;
            });
          },
          onError: (Object _) {
            if (mounted) setState(() => _busy = false);
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        height: widget.height,
        child: Column(
          children: <Widget>[
            SukoonAiProviderPicker(
              provider: _provider,
              modelId: _modelId,
              config: _client.config,
              onChanged: (SukoonAiProvider p, String modelId) => setState(() {
                _provider = p;
                _modelId = modelId;
              }),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: SukoonRadius.petalLarge,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: _messages.isEmpty && _streaming.isEmpty
                    ? Center(
                        child: Text(
                          'اسأل أي شيء — الرد التجريبي يعمل بدون مفتاح',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView(
                        children: <Widget>[
                          for (final SukoonAiMessage m in _messages)
                            _Bubble(message: m),
                          if (_streaming.isNotEmpty)
                            _Bubble(
                              message: SukoonAiMessage.assistant(_streaming),
                            ),
                          if (_busy && _streaming.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(8),
                              child: LinearProgressIndicator(),
                            ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'اكتب سؤالك بالعربية…',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _busy ? null : _send,
                  child: const Text('إرسال'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final SukoonAiMessage message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool user = message.role == SukoonAiRole.user;
    return Align(
      alignment: user
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: user ? scheme.primaryContainer : scheme.surface,
          borderRadius: BorderRadius.circular(SukoonRadius.lg),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Text(message.text),
      ),
    );
  }
}
