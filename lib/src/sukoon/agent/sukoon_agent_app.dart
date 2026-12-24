// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Agent Kit Pro (v9): the composer and the one-liner agent app.
//
//   void main() => runApp(const SukoonAgentApp());
//
// gives a complete AI-agent chat app — charcoal luxury dark by default,
// light via theme, history drawer grouped by day, model picker,
// settings, simulated streaming with reasoning + tool calls — in the
// Sukoon identity. Wire [SukoonAgentApp.onSend] to your real backend
// when ready; the UI never needs to change.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app.dart';
import '../../app_bar.dart';
import '../../bottom_sheet.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../divider.dart';
import '../../drawer.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../list_tile.dart';
import '../../material.dart';
import '../../outlined_button.dart';
import '../../scaffold.dart';
import '../../snack_bar.dart';
import '../../snack_bar_theme.dart';
import '../../switch_list_tile.dart';
import '../../text_field.dart';
import '../../theme.dart';
import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';
import '../sukoon_theme.dart';
import '../sukoon_tokens.dart';
import 'sukoon_agent_models.dart';
import 'sukoon_agent_widgets.dart';

/// The agent composer: a petal field with attach `+`, a model pill
/// (name + effort), mic, and a voice-waveform button that morphs into
/// send as soon as there is text. While generating it becomes a stop
/// button; queued messages show as a quiet badge. `@file` context chips
/// sit above the field; a token/char counter appears while typing.
class SukoonComposerPro extends StatefulWidget {
  const SukoonComposerPro({
    super.key,
    this.controller,
    this.onSend,
    this.onStop,
    this.onAttach,
    this.onModelTap,
    this.onVoice,
    this.modelName = 'Sukoon Pro',
    this.effort = '',
    this.generating = false,
    this.queuedCount = 0,
    this.contextChips = const <String>[],
    this.onRemoveChip,
    this.hintText,
    this.autofocus = false,
  });

  /// External text controller; one is created internally when null.
  final TextEditingController? controller;

  /// Called with the trimmed text when the user sends.
  final ValueChanged<String>? onSend;

  /// Called when the stop button is tapped while [generating].
  final VoidCallback? onStop;

  /// Attach `+` tapped.
  final VoidCallback? onAttach;

  /// Model pill tapped (open your model picker).
  final VoidCallback? onModelTap;

  /// Voice-waveform button tapped while the field is empty.
  final VoidCallback? onVoice;

  /// Model name shown in the pill.
  final String modelName;

  /// Effort label shown after the name, e.g. «عميق».
  final String effort;

  /// Agent is generating — send morphs to stop (unless typing a queued
  /// follow-up, which keeps send available).
  final bool generating;

  /// Messages waiting in the queue.
  final int queuedCount;

  /// `@file` context chips above the field.
  final List<String> contextChips;

  /// Chip remove callback; receives the chip label.
  final ValueChanged<String>? onRemoveChip;

  /// Field hint; defaults to «اطلب من سكون أي حاجة…».
  final String? hintText;

  /// Focus the field on mount.
  final bool autofocus;

  @override
  State<SukoonComposerPro> createState() => _SukoonComposerProState();
}

class _SukoonComposerProState extends State<SukoonComposerPro> {
  TextEditingController? _ownController;
  final FocusNode _focusNode = FocusNode();

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(SukoonComposerPro oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_onTextChanged);
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _ownController?.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  bool get _hasText => _controller.text.trim().isNotEmpty;

  void _send() {
    final String text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    widget.onSend?.call(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    final int chars = _controller.text.length;
    final int approxTokens = (chars / 4).ceil();
    final bool showStop = widget.generating && !_hasText;
    return Container(
      decoration: BoxDecoration(
        color: dark
            ? SukoonAgentColors.charcoalSurface
            : scheme.surfaceContainerLowest,
        borderRadius: SukoonRadius.petal,
        border: Border.all(
          color: _focusNode.hasFocus
              ? scheme.primary.withValues(alpha: 0.55)
              : sukoonAgentHairline(context),
          width: _focusNode.hasFocus ? 1.2 : 0.8,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: dark ? 0.35 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.contextChips.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 8, 2),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final String chip in widget.contextChips)
                    SukoonAgentContextChip(
                      label: chip,
                      onRemove: widget.onRemoveChip == null
                          ? null
                          : () => widget.onRemoveChip!(chip),
                    ),
                ],
              ),
            ),
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: widget.autofocus,
            minLines: 1,
            maxLines: 6,
            textInputAction: TextInputAction.newline,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            decoration: InputDecoration(
              hintText:
                  widget.hintText ??
                  sukoonAgentLabel(
                    context,
                    'اطلب من سكون أي حاجة…',
                    'Ask Sukoon anything…',
                  ),
              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsetsDirectional.fromSTEB(
                10,
                10,
                10,
                6,
              ),
            ),
            onSubmitted: (_) => _send(),
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              _ComposerIconButton(
                icon: Icons.add_rounded,
                label: sukoonAgentLabel(context, 'إرفاق', 'Attach'),
                onTap: widget.onAttach,
              ),
              const SizedBox(width: 2),
              Flexible(
                flex: 3,
                child: Semantics(
                  button: true,
                  label: sukoonAgentLabel(
                    context,
                    'النموذج ${widget.modelName}',
                    'Model ${widget.modelName}',
                  ),
                  child: InkWell(
                    onTap: widget.onModelTap,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.20),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const SukoonSeedDot(size: 6),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              widget.effort.isEmpty
                                  ? widget.modelName
                                  : '${widget.modelName} · ${widget.effort}',
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                                height: 1.15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              if (_hasText) ...<Widget>[
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '~$approxTokens tok · $chars',
                    style: sukoonAgentMono(
                      context,
                      fontSize: 10.5,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (widget.queuedCount > 0) ...<Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (dark ? SukoonColors.darkSeed : SukoonColors.lightSeed)
                            .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.queue_rounded,
                        size: 13,
                        color: dark
                            ? SukoonColors.darkSeed
                            : SukoonColors.lightSeed,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.queuedCount}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: dark
                              ? SukoonColors.darkSeed
                              : SukoonColors.lightSeed,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
              ],
              _ComposerIconButton(
                icon: Icons.mic_rounded,
                label: sukoonAgentLabel(context, 'إملاء صوتي', 'Dictate'),
                onTap: widget.onVoice,
              ),
              const SizedBox(width: 4),
              _MorphSendButton(
                state: showStop
                    ? _MorphState.stop
                    : _hasText
                    ? _MorphState.send
                    : _MorphState.voice,
                onTap: showStop
                    ? widget.onStop
                    : _hasText
                    ? _send
                    : widget.onVoice,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComposerIconButton extends StatelessWidget {
  const _ComposerIconButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: sukoonAgentHairline(context), width: 0.8),
          ),
          child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

enum _MorphState { voice, send, stop }

/// The composer's morphing action: animated voice waveform when idle,
/// send arrow when there is text, stop square while generating.
class _MorphSendButton extends StatelessWidget {
  const _MorphSendButton({required this.state, this.onTap});

  final _MorphState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String label = switch (state) {
      _MorphState.voice => sukoonAgentLabel(
        context,
        'محادثة صوتية',
        'Voice chat',
      ),
      _MorphState.send => sukoonAgentLabel(context, 'إرسال', 'Send'),
      _MorphState.stop => sukoonAgentLabel(context, 'إيقاف', 'Stop'),
    };
    final Color background = switch (state) {
      _MorphState.voice => scheme.primary.withValues(alpha: 0.14),
      _MorphState.send => scheme.primary,
      _MorphState.stop => SukoonAgentColors.removed(
        context,
      ).withValues(alpha: 0.16),
    };
    return Semantics(
      button: true,
      label: label,
      child: AnimatedContainer(
        duration: SukoonMotion.bloom,
        curve: SukoonMotion.travelCurve,
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(16),
            topEnd: Radius.circular(16),
            bottomEnd: Radius.circular(16),
            bottomStart: Radius.circular(6),
          ),
          border: Border.all(
            color: state == _MorphState.send
                ? Colors.transparent
                : sukoonAgentHairline(context),
            width: 0.8,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedSwitcher(
              duration: SukoonMotion.quick,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: switch (state) {
                _MorphState.voice => _VoiceWaveform(
                  key: const ValueKey<String>('voice'),
                  color: scheme.primary,
                ),
                _MorphState.send => Icon(
                  Icons.arrow_upward_rounded,
                  key: const ValueKey<String>('send'),
                  size: 21,
                  color: scheme.onPrimary,
                ),
                _MorphState.stop => Icon(
                  Icons.stop_rounded,
                  key: const ValueKey<String>('stop'),
                  size: 20,
                  color: SukoonAgentColors.removed(context),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Five breathing waveform bars (Seed Bloom rhythm). Static under
/// reduced-motion.
class _VoiceWaveform extends StatefulWidget {
  const _VoiceWaveform({super.key, required this.color});

  final Color color;

  @override
  State<_VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<_VoiceWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < 5; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 2.5),
                Container(
                  width: 3,
                  height:
                      7 +
                      11 *
                          (0.5 +
                              0.5 *
                                  math.sin(
                                    (_controller.value * 2 * math.pi) + i * 0.9,
                                  )),
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Default model lineup for the agent app (simulated; rename freely).
const List<SukoonAgentModel> sukoonAgentModels = <SukoonAgentModel>[
  SukoonAgentModel(
    name: 'Sukoon Pro',
    effort: 'عميق',
    description: 'تفكير طويل وأدوات كاملة للمهام المعقدة',
  ),
  SukoonAgentModel(
    name: 'Sukoon Fast',
    effort: 'سريع',
    description: 'إجابات خاطفة للمهام اليومية',
  ),
  SukoonAgentModel(
    name: 'Sukoon Code',
    effort: 'برمجة',
    description: 'متخصص في قراءة المشاريع وتعديل الكود',
  ),
];

/// The one-liner agent app: `runApp(const SukoonAgentApp())`.
///
/// Dark charcoal luxury by default, light theme one tap away in
/// settings, Arabic RTL first. Sending a message runs a simulated
/// agent turn — reasoning, tool calls with diff pills, streamed text,
/// files-changed bar — so the app feels alive before any backend
/// exists. [onSend] fires for every real user message: wire it to your
/// API and keep the UI.
class SukoonAgentApp extends StatefulWidget {
  const SukoonAgentApp({
    super.key,
    this.title = 'سكون Agent',
    this.userName,
    this.models = sukoonAgentModels,
    this.initialMessages = const <SukoonAgentMessage>[],
    this.sessions,
    this.onSend,
    this.onStop,
    this.locale = const Locale('ar'),
    this.initialThemeMode = ThemeMode.dark,
  });

  /// App / app-bar title.
  final String title;

  /// Greeting name in the empty state.
  final String? userName;

  /// Selectable models.
  final List<SukoonAgentModel> models;

  /// Messages the thread starts with.
  final List<SukoonAgentMessage> initialMessages;

  /// History-drawer sessions; sensible Arabic defaults when null.
  final List<SukoonAgentSession>? sessions;

  /// Fires for every user message — your backend hook.
  final ValueChanged<String>? onSend;

  /// Fires when the user stops a run.
  final VoidCallback? onStop;

  /// App locale (Arabic RTL by default).
  final Locale locale;

  /// Starting theme mode (charcoal dark by default).
  final ThemeMode initialThemeMode;

  @override
  State<SukoonAgentApp> createState() => _SukoonAgentAppState();
}

class _SukoonAgentAppState extends State<SukoonAgentApp> {
  late ThemeMode _themeMode = widget.initialThemeMode;

  ThemeData get _darkTheme {
    final ThemeData base = SukoonTheme.dark();
    return base.copyWith(
      scaffoldBackgroundColor: SukoonAgentColors.charcoalBackground,
      colorScheme: base.colorScheme.copyWith(
        surface: SukoonAgentColors.charcoalBackground,
        surfaceContainerLowest: SukoonAgentColors.charcoalCode,
        surfaceContainerLow: SukoonAgentColors.charcoalSurface,
        surfaceContainer: SukoonAgentColors.charcoalSurface,
        surfaceContainerHigh: SukoonAgentColors.charcoalRaised,
        surfaceContainerHighest: const Color(0xFF2A2F37),
        outlineVariant: const Color(0xFF2E333B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SukoonApp(
      title: widget.title,
      locale: widget.locale,
      themeMode: _themeMode,
      theme: SukoonTheme.light(),
      darkTheme: _darkTheme,
      home: SukoonAgentScreen(
        title: widget.title,
        userName: widget.userName,
        models: widget.models,
        initialMessages: widget.initialMessages,
        sessions: widget.sessions,
        onSend: widget.onSend,
        onStop: widget.onStop,
        darkMode: _themeMode == ThemeMode.dark,
        onDarkModeChanged: (bool dark) => setState(
          () => _themeMode = dark ? ThemeMode.dark : ThemeMode.light,
        ),
      ),
    );
  }
}

/// The full agent screen (app bar, thread, composer, history drawer,
/// model picker, settings) for embedding inside your own app shell.
/// [SukoonAgentApp] wraps this with themes + localization.
class SukoonAgentScreen extends StatefulWidget {
  const SukoonAgentScreen({
    super.key,
    this.title = 'سكون Agent',
    this.userName,
    this.models = sukoonAgentModels,
    this.initialMessages = const <SukoonAgentMessage>[],
    this.sessions,
    this.onSend,
    this.onStop,
    this.darkMode = true,
    this.onDarkModeChanged,
  });

  /// App-bar title.
  final String title;

  /// Greeting name in the empty state.
  final String? userName;

  /// Selectable models.
  final List<SukoonAgentModel> models;

  /// Messages the thread starts with.
  final List<SukoonAgentMessage> initialMessages;

  /// History-drawer sessions; sensible Arabic defaults when null.
  final List<SukoonAgentSession>? sessions;

  /// Fires for every user message — your backend hook.
  final ValueChanged<String>? onSend;

  /// Fires when the user stops a run.
  final VoidCallback? onStop;

  /// Whether dark mode is currently on (settings switch state).
  final bool darkMode;

  /// Settings dark-mode toggle callback.
  final ValueChanged<bool>? onDarkModeChanged;

  @override
  State<SukoonAgentScreen> createState() => _SukoonAgentScreenState();
}

class _SukoonAgentScreenState extends State<SukoonAgentScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _composerController = TextEditingController();
  late List<SukoonAgentMessage> _messages = List<SukoonAgentMessage>.of(
    widget.initialMessages,
  );
  late SukoonAgentModel _model = widget.models.first;
  List<SukoonAgentStep> _steps = const <SukoonAgentStep>[];
  List<SukoonFileChange> _pendingFiles = const <SukoonFileChange>[];
  bool _filesApplied = false;
  bool _generating = false;
  bool _showScrollFab = false;
  bool _hasNewBelow = false;
  final List<String> _queue = <String>[];
  final List<String> _contextChips = <String>[];
  final List<Timer> _timers = <Timer>[];
  int _runToken = 0;

  static const List<SukoonAgentSession> _defaultSessions = <SukoonAgentSession>[
    SukoonAgentSession(
      title: 'إصلاح شاشة الدفع وإضافة تأكيد بالبصمة',
      group: 'اليوم',
      subtitle: 'Sukoon Pro · قبل ساعة',
    ),
    SukoonAgentSession(
      title: 'مراجعة أداء قائمة المنتجات',
      group: 'اليوم',
      subtitle: 'Sukoon Code · قبل ٣ ساعات',
    ),
    SukoonAgentSession(
      title: 'تصميم صفحة هبوط هادية للمكتبة',
      group: 'أمس',
      subtitle: 'Sukoon Pro',
    ),
    SukoonAgentSession(
      title: 'كتابة اختبارات لخدمة الطلبات',
      group: 'الأسبوع الماضي',
      subtitle: 'Sukoon Fast',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    for (final Timer timer in _timers) {
      timer.cancel();
    }
    _scrollController.dispose();
    _composerController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    final bool farFromBottom = position.maxScrollExtent - position.pixels > 260;
    if (farFromBottom != _showScrollFab) {
      setState(() {
        _showScrollFab = farFromBottom;
        if (!farFromBottom) {
          _hasNewBelow = false;
        }
      });
    }
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }
      final double target = _scrollController.position.maxScrollExtent;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: SukoonMotion.travel,
          curve: SukoonMotion.travelCurve,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  void _after(Duration delay, int token, VoidCallback action) {
    _timers.add(
      Timer(delay, () {
        if (!mounted || token != _runToken) {
          return;
        }
        action();
      }),
    );
  }

  void _replaceLast(SukoonAgentMessage message) {
    setState(() {
      _messages = <SukoonAgentMessage>[
        ..._messages.take(_messages.length - 1),
        message,
      ];
    });
    if (_showScrollFab) {
      setState(() => _hasNewBelow = true);
    } else {
      _scrollToBottom();
    }
  }

  Future<void> _handleSend(String text) async {
    if (_generating) {
      final SukoonQueueAction? action = await showSukoonQueueMenu(context);
      if (!mounted || action == null) {
        _composerController.text = text;
        return;
      }
      switch (action) {
        case SukoonQueueAction.queue:
          setState(() => _queue.add(text));
          return;
        case SukoonQueueAction.steer:
          setState(() {
            _messages = <SukoonAgentMessage>[
              ..._messages,
              SukoonAgentMessage.user(text),
              const SukoonAgentMessage(
                role: SukoonAgentRole.system,
                text: 'وصل التوجيه للوكيل وهو شغال',
              ),
            ];
          });
          _scrollToBottom();
          return;
        case SukoonQueueAction.stop:
          _stopRun();
          break;
      }
    }
    _startRun(text);
  }

  void _startRun(String text) {
    widget.onSend?.call(text);
    final int token = ++_runToken;
    final List<String> chips = List<String>.of(_contextChips);
    setState(() {
      _contextChips.clear();
      _generating = true;
      _filesApplied = false;
      _pendingFiles = const <SukoonFileChange>[];
      _messages = <SukoonAgentMessage>[
        ..._messages,
        SukoonAgentMessage.user(text, contextChips: chips),
        const SukoonAgentMessage.assistant('', isThinking: true),
      ];
      _steps = const <SukoonAgentStep>[
        SukoonAgentStep(
          title: 'فهم الطلب',
          subtitle: 'قراءة السياق والملفات المرفقة',
          status: SukoonStepStatus.active,
        ),
        SukoonAgentStep(title: 'تنفيذ التعديلات'),
        SukoonAgentStep(title: 'التحقق والاختبار'),
        SukoonAgentStep(title: 'الملخص النهائي'),
      ];
    });
    _scrollToBottom();

    SukoonAgentMessage current = _messages.last;
    void update(SukoonAgentMessage next) {
      current = next;
      _replaceLast(next);
    }

    // 1) Reasoning lands.
    _after(const Duration(milliseconds: 1400), token, () {
      update(
        current.copyWith(
          isThinking: false,
          reasoning:
              'هبدأ بقراءة الملفات المرتبطة بالطلب، بعدين أعدّل بأقل تغيير '
              'ممكن وأتحقق بالتحليل والاختبارات قبل ما ألخّص.',
          reasoningDuration: const Duration(seconds: 4),
        ),
      );
      setState(() {
        _steps = <SukoonAgentStep>[
          _steps[0].copyWith(status: SukoonStepStatus.done),
          _steps[1].copyWith(status: SukoonStepStatus.active),
          _steps[2],
          _steps[3],
        ];
      });
    });

    // 2) Tool calls appear one by one.
    const List<SukoonToolCall> planned = <SukoonToolCall>[
      SukoonToolCall(
        kind: SukoonToolKind.read,
        title: 'قرأ المشروع',
        path: 'lib/main.dart',
        status: SukoonToolStatus.running,
      ),
      SukoonToolCall(
        kind: SukoonToolKind.edit,
        title: 'عدّل الشاشة الرئيسية',
        path: 'lib/features/home/home_screen.dart',
        added: 86,
        removed: 24,
        detail: 'أعاد ترتيب التخطيط بهدوء وحسّن التباعد والألوان.',
        status: SukoonToolStatus.running,
      ),
      SukoonToolCall(
        kind: SukoonToolKind.run,
        title: 'نفّذ التحليل',
        path: 'flutter analyze',
        output: 'Analyzing…\nNo issues found! (ran in 3.2s)',
        status: SukoonToolStatus.running,
      ),
    ];
    for (int i = 0; i < planned.length; i++) {
      _after(Duration(milliseconds: 1900 + i * 1100), token, () {
        update(
          current.copyWith(
            toolCalls: <SukoonToolCall>[...current.toolCalls, planned[i]],
          ),
        );
      });
      _after(Duration(milliseconds: 2600 + i * 1100), token, () {
        final List<SukoonToolCall> calls = List<SukoonToolCall>.of(
          current.toolCalls,
        );
        if (i < calls.length) {
          calls[i] = calls[i].copyWith(status: SukoonToolStatus.done);
          update(current.copyWith(toolCalls: calls));
        }
      });
    }

    // 3) Streamed answer + files bar.
    const String answer =
        'خلصت ✅ عدّلت الشاشة الرئيسية بهدوء: تباعد أريح، ألوان '
        'متناسقة مع هوية سكون، وحركة Seed Bloom ناعمة. التحليل '
        'نضيف من غير أي ملاحظات، والتغييرات جاهزة للتطبيق تحت.';
    final List<String> words = answer.split(' ');
    final int streamStart = 1900 + planned.length * 1100 + 500;
    for (int i = 0; i < words.length; i++) {
      _after(Duration(milliseconds: streamStart + i * 55), token, () {
        update(
          current.copyWith(
            text: words.take(i + 1).join(' '),
            isStreaming: i < words.length - 1,
          ),
        );
      });
    }
    _after(
      Duration(milliseconds: streamStart + words.length * 55 + 250),
      token,
      () {
        setState(() {
          _generating = false;
          _pendingFiles = const <SukoonFileChange>[
            SukoonFileChange(
              path: 'lib/features/home/home_screen.dart',
              added: 86,
              removed: 24,
            ),
            SukoonFileChange(
              path: 'lib/features/home/home_theme.dart',
              added: 32,
              removed: 6,
            ),
          ];
          _steps = <SukoonAgentStep>[
            for (final SukoonAgentStep step in _steps)
              step.copyWith(status: SukoonStepStatus.done),
          ];
        });
        _scrollToBottom();
        if (_queue.isNotEmpty) {
          final String next = _queue.removeAt(0);
          _startRun(next);
        }
      },
    );
  }

  void _stopRun() {
    _runToken++;
    widget.onStop?.call();
    setState(() {
      _generating = false;
      if (_messages.isNotEmpty &&
          _messages.last.role == SukoonAgentRole.assistant) {
        final SukoonAgentMessage last = _messages.last;
        _messages = <SukoonAgentMessage>[
          ..._messages.take(_messages.length - 1),
          last.copyWith(
            isThinking: false,
            isStreaming: false,
            text: last.text.isEmpty
                ? sukoonAgentLabel(
                    context,
                    'تمام، وقّفت هنا. كمّل من أي نقطة تحبها.',
                    'Stopped here. Continue from anywhere you like.',
                  )
                : last.text,
            toolCalls: <SukoonToolCall>[
              for (final SukoonToolCall call in last.toolCalls)
                call.status == SukoonToolStatus.running
                    ? call.copyWith(status: SukoonToolStatus.error)
                    : call,
            ],
          ),
        ];
      }
      _steps = <SukoonAgentStep>[
        for (final SukoonAgentStep step in _steps)
          step.status == SukoonStepStatus.active
              ? step.copyWith(status: SukoonStepStatus.error)
              : step,
      ];
    });
  }

  void _newChat() {
    _runToken++;
    setState(() {
      _messages = const <SukoonAgentMessage>[];
      _generating = false;
      _pendingFiles = const <SukoonFileChange>[];
      _steps = const <SukoonAgentStep>[];
      _queue.clear();
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SukoonRadius.md),
        ),
      ),
    );
  }

  Future<void> _pickModel() async {
    final SukoonAgentModel? picked =
        await showModalBottomSheet<SukoonAgentModel>(
          context: context,
          showDragHandle: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.vertical(
              top: Radius.circular(SukoonRadius.xl),
            ),
          ),
          builder: (BuildContext sheetContext) {
            final ThemeData theme = Theme.of(sheetContext);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      sukoonAgentLabel(
                        sheetContext,
                        'اختر النموذج',
                        'Choose a model',
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final SukoonAgentModel model in widget.models)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _ModelOption(
                          model: model,
                          selected: model.name == _model.name,
                          onTap: () => Navigator.of(sheetContext).pop(model),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
    if (picked != null && mounted) {
      setState(() => _model = picked);
    }
  }

  Future<void> _openSettings() async {
    bool sounds = false;
    bool haptics = true;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.vertical(
          top: Radius.circular(SukoonRadius.xl),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            final ThemeData theme = Theme.of(context);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      sukoonAgentLabel(context, 'الإعدادات', 'Settings'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.dark_mode_rounded),
                      title: Text(
                        sukoonAgentLabel(
                          context,
                          'الوضع الليلي الفحمي',
                          'Charcoal dark mode',
                        ),
                      ),
                      value: widget.darkMode,
                      onChanged: (bool value) {
                        widget.onDarkModeChanged?.call(value);
                        setSheetState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.volume_up_rounded),
                      title: Text(
                        sukoonAgentLabel(
                          context,
                          'أصوات الواجهة',
                          'Interface sounds',
                        ),
                      ),
                      value: sounds,
                      onChanged: (bool value) =>
                          setSheetState(() => sounds = value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(Icons.vibration_rounded),
                      title: Text(
                        sukoonAgentLabel(
                          context,
                          'اهتزاز خفيف',
                          'Gentle haptics',
                        ),
                      ),
                      value: haptics,
                      onChanged: (bool value) =>
                          setSheetState(() => haptics = value),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<SukoonAgentSession> sessions =
        widget.sessions ?? _defaultSessions;
    final List<String> groups = <String>[];
    for (final SukoonAgentSession session in sessions) {
      if (!groups.contains(session.group)) {
        groups.add(session.group);
      }
    }
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: Row(
                children: <Widget>[
                  const SukoonSeedDot(size: 9),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  _newChat();
                },
                icon: const Icon(Icons.edit_square, size: 18),
                label: Text(
                  sukoonAgentLabel(context, 'محادثة جديدة', 'New chat'),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                children: <Widget>[
                  for (final String group in groups) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 14, 10, 6),
                      child: Text(
                        group,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    for (final SukoonAgentSession session in sessions.where(
                      (SukoonAgentSession s) => s.group == group,
                    ))
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(SukoonRadius.md),
                        ),
                        leading: Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 19,
                          color: scheme.onSurfaceVariant,
                        ),
                        title: Text(
                          session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: session.subtitle == null
                            ? null
                            : Text(
                                session.subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                        onTap: () {
                          Navigator.of(context).pop();
                          _snack(session.title);
                        },
                      ),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: Text(sukoonAgentLabel(context, 'الإعدادات', 'Settings')),
              onTap: () {
                Navigator.of(context).pop();
                _openSettings();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<String> suggestions = <String>[
      sukoonAgentLabel(
        context,
        'ابنِ لي شاشة دفع هادية وفخمة',
        'Build me a calm, luxurious checkout screen',
      ),
      sukoonAgentLabel(
        context,
        'راجع المشروع واقترح تحسينات',
        'Review the project and suggest improvements',
      ),
      sukoonAgentLabel(
        context,
        'اكتب اختبارات لخدمة الطلبات',
        'Write tests for the orders service',
      ),
    ];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    scheme.primary.withValues(alpha: 0.30),
                    scheme.primary.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(28),
                  topEnd: Radius.circular(28),
                  bottomEnd: Radius.circular(28),
                  bottomStart: Radius.circular(10),
                ),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.30),
                  width: 0.9,
                ),
              ),
              child: const Center(child: SukoonSeedDot(size: 16)),
            ),
            const SizedBox(height: 22),
            Text(
              widget.userName == null
                  ? sukoonAgentLabel(
                      context,
                      'أهلًا بيك في سكون',
                      'Welcome to Sukoon',
                    )
                  : sukoonAgentLabel(
                      context,
                      'أهلًا ${widget.userName}، نبني إيه النهارده؟',
                      'Hi ${widget.userName}, what shall we build?',
                    ),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              sukoonAgentLabel(
                context,
                'اطلب أي حاجة، والوكيل هيخطط وينفّذ ويتحقق قدامك خطوة بخطوة.',
                'Ask for anything — the agent plans, builds and verifies '
                    'in front of you, step by step.',
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 26),
            for (final String suggestion in suggestions)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _handleSend(suggestion),
                    style: OutlinedButton.styleFrom(
                      alignment: AlignmentDirectional.centerStart,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      side: BorderSide(color: sukoonAgentHairline(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: SukoonRadius.petalSmall,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 17,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            suggestion,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Widget? footer = _pendingFiles.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SukoonFilesChangedBar(
                files: _pendingFiles,
                applied: _filesApplied,
                onApply: () {
                  setState(() => _filesApplied = true);
                  _snack(
                    sukoonAgentLabel(
                      context,
                      'تم تطبيق التغييرات بنجاح',
                      'Changes applied',
                    ),
                  );
                },
                onFileTap: (SukoonFileChange file) => _snack(file.path),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const SukoonReviewBadge(),
                  const Spacer(),
                  SukoonCreatePrButton(
                    branch: 'sukoon/agent-home',
                    onPressed: () => _snack(
                      sukoonAgentLabel(
                        context,
                        'طلب السحب جاهز للمراجعة',
                        'Pull request ready for review',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            const SukoonSeedDot(size: 8),
            const SizedBox(width: 9),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _model.effort.isEmpty
                        ? _model.name
                        : '${_model.name} · ${_model.effort}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          if (_steps.isNotEmpty)
            IconButton(
              tooltip: sukoonAgentLabel(context, 'ملخص المهمة', 'Task summary'),
              icon: const Icon(Icons.account_tree_rounded),
              onPressed: () => showSukoonSummarySheet(context, steps: _steps),
            ),
          IconButton(
            tooltip: sukoonAgentLabel(context, 'محادثة جديدة', 'New chat'),
            icon: const Icon(Icons.edit_square),
            onPressed: _newChat,
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: SukoonAgentThread(
                    messages: _messages,
                    controller: _scrollController,
                    footer: footer,
                    emptyState: _buildEmptyState(context),
                    onRetry: (SukoonAgentMessage message) => _startRun(
                      sukoonAgentLabel(
                        context,
                        'حاول تاني من فضلك',
                        'Please try again',
                      ),
                    ),
                    onFork: (int index) => _snack(
                      sukoonAgentLabel(
                        context,
                        'اتفرّعت محادثة جديدة من هنا',
                        'Forked a new conversation from here',
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: 14,
                  end: 18,
                  child: SukoonScrollToBottomFab(
                    visible: _showScrollFab,
                    hasNewMessages: _hasNewBelow,
                    onPressed: () => _scrollToBottom(),
                  ),
                ),
              ],
            ),
          ),
          if (_generating)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(22, 2, 22, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SukoonStillWorking(onStop: _stopRun),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: SukoonComposerPro(
                controller: _composerController,
                modelName: _model.name,
                effort: _model.effort,
                generating: _generating,
                queuedCount: _queue.length,
                contextChips: _contextChips,
                onRemoveChip: (String chip) =>
                    setState(() => _contextChips.remove(chip)),
                onSend: _handleSend,
                onStop: _stopRun,
                onModelTap: _pickModel,
                onAttach: () {
                  const String sample = 'lib/main.dart';
                  if (!_contextChips.contains(sample)) {
                    setState(() => _contextChips.add(sample));
                  }
                },
                onVoice: () => _snack(
                  sukoonAgentLabel(
                    context,
                    'المحادثة الصوتية جاية قريبًا',
                    'Voice chat is coming soon',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModelOption extends StatelessWidget {
  const _ModelOption({
    required this.model,
    required this.selected,
    required this.onTap,
  });

  final SukoonAgentModel model;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: model.name,
      child: Material(
        color: selected
            ? scheme.primary.withValues(alpha: 0.10)
            : scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petalSmall,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: SukoonRadius.petalSmall,
              border: Border.all(
                color: selected
                    ? scheme.primary.withValues(alpha: 0.45)
                    : sukoonAgentHairline(context),
                width: selected ? 1.2 : 0.8,
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              model.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          if (model.effort.isNotEmpty) ...<Widget>[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(
                                  SukoonRadius.pill,
                                ),
                              ),
                              child: Text(
                                model.effort,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.primary,
                                  height: 1.15,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (model.description.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          model.description,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 21,
                    color: scheme.primary,
                  )
                else
                  Icon(Icons.circle_outlined, size: 21, color: scheme.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
