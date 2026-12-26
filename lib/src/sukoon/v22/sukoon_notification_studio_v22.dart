// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v22 — notification studio with native code generation.
///
/// v21's designer exported a Dart snippet. v22 exports the *system*
/// half too: [SukoonNativeCodeGenerator] turns a v21
/// [SukoonNotificationDraft] into ready-to-paste Android Kotlin
/// (NotificationChannel + NotificationCompat, MediaStyle for media),
/// iOS Swift (UNUserNotificationCenter content + category actions,
/// interruption levels, Now Playing notes for media) and Flutter Dart.
/// [SukoonNotificationStudioV22] is the editor around it: title, body,
/// channel, importance, kind and actions, a live shade preview, and
/// Flutter / Kotlin / Swift code tabs with a copy button.
///
/// Honesty: generated code is a correct starting point, not a posted
/// notification — your app still owns permissions, PendingIntents,
/// artwork loading and (for critical alerts / Live Activities) Apple
/// entitlements. Strings are escaped for each target language.
///
/// Calm frosted glass, black island accents, petal corners, one gold
/// seed, Arabic RTL first, **no glow anywhere**.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart'
    show
        Icons,
        InputDecoration,
        Material,
        MaterialType,
        OutlineInputBorder,
        SelectableText,
        TextField;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalMaterialLocalizations, GlobalWidgetsLocalizations;

import '../v20/sukoon_media_playback_v20.dart';
import '../v21/sukoon_media_notif_v21.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20/v21 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _inkDark = Color(0xFF15231A);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.35}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.dark = true,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final bool dark;
  final EdgeInsets padding;

  static const double radius = 26;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return ClipRRect(
      borderRadius: _petal(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF1C241C).withValues(alpha: 0.82)
                : const Color(0xFFFBF9F1).withValues(alpha: 0.85),
            borderRadius: _petal(radius),
            border: Border.all(color: ink.withValues(alpha: 0.10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Native code generator
// ---------------------------------------------------------------------------

String _escDart(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll(r'$', r'\$')
    .replaceAll('\n', r'\n');

String _escKotlin(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll('"', r'\"')
    .replaceAll(r'$', r'\$')
    .replaceAll('\n', r'\n');

String _escSwift(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll('"', r'\"')
    .replaceAll(r'\(', r'\\(')
    .replaceAll('\n', r'\n');

/// Turns a [SukoonNotificationDraft] into native + Flutter code.
/// Pure string generation — deterministic, no I/O.
abstract final class SukoonNativeCodeGenerator {
  static String _androidImportance(SukoonNotificationImportance i) =>
      switch (i) {
        SukoonNotificationImportance.min => 'IMPORTANCE_MIN',
        SukoonNotificationImportance.low => 'IMPORTANCE_LOW',
        SukoonNotificationImportance.normal => 'IMPORTANCE_DEFAULT',
        SukoonNotificationImportance.high => 'IMPORTANCE_HIGH',
        SukoonNotificationImportance.max => 'IMPORTANCE_MAX',
      };

  static String _androidPriority(SukoonNotificationImportance i) => switch (i) {
    SukoonNotificationImportance.min => 'PRIORITY_MIN',
    SukoonNotificationImportance.low => 'PRIORITY_LOW',
    SukoonNotificationImportance.normal => 'PRIORITY_DEFAULT',
    SukoonNotificationImportance.high => 'PRIORITY_HIGH',
    SukoonNotificationImportance.max => 'PRIORITY_MAX',
  };

  static String _iosInterruption(SukoonNotificationImportance i) => switch (i) {
    SukoonNotificationImportance.min => '.passive',
    SukoonNotificationImportance.low => '.passive',
    SukoonNotificationImportance.normal => '.active',
    SukoonNotificationImportance.high => '.timeSensitive',
    SukoonNotificationImportance.max => '.critical',
  };

  /// Android Kotlin: channel creation + NotificationCompat builder.
  /// Media drafts get MediaStyle with compact-view actions; call
  /// drafts get CATEGORY_CALL; progress/messaging/big-text/big-picture
  /// map to their platform styles.
  static String androidKotlin(SukoonNotificationDraft draft) {
    final SukoonChannelSpec channel = draft.channel;
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon UI v22 — generated Android notification')
      ..writeln(
        '// Channel "${channel.id}" (${channel.nameAr}), '
        'importance ${draft.importance.labelAr}.',
      )
      ..writeln('import android.app.NotificationChannel')
      ..writeln('import android.app.NotificationManager')
      ..writeln('import android.content.Context')
      ..writeln('import androidx.core.app.NotificationCompat')
      ..writeln('import androidx.media.app.NotificationCompat.MediaStyle')
      ..writeln()
      ..writeln('fun postSukoonNotification(context: Context) {')
      ..writeln('    val channelId = "${_escKotlin(draft.channelId)}"')
      ..writeln('    val manager =')
      ..writeln(
        '        context.getSystemService(NotificationManager::class.java)',
      )
      ..writeln('    val channel = NotificationChannel(')
      ..writeln('        channelId,')
      ..writeln('        "${_escKotlin(channel.nameAr)}",')
      ..writeln(
        '        NotificationManager.${_androidImportance(draft.importance)},',
      )
      ..writeln('    ).apply {')
      ..writeln('        description = "${_escKotlin(channel.descriptionAr)}"')
      ..writeln('        setShowBadge(${channel.badge.isVisible})')
      ..writeln('    }')
      ..writeln('    manager.createNotificationChannel(channel)')
      ..writeln()
      ..writeln(
        '    val builder = NotificationCompat.Builder(context, channelId)',
      )
      ..writeln('        .setSmallIcon(R.drawable.ic_sukoon_seed)')
      ..writeln('        .setContentTitle("${_escKotlin(draft.title)}")')
      ..writeln('        .setContentText("${_escKotlin(draft.body)}")')
      ..writeln(
        '        .setPriority(NotificationCompat.${_androidPriority(draft.importance)})',
      )
      ..writeln('        .setGroup(channelId)')
      ..writeln('        .setAutoCancel(true)');

    switch (draft.kind) {
      case SukoonDesignerKind.media:
        b
          ..writeln(
            '        .setCategory(NotificationCompat.CATEGORY_TRANSPORT)',
          )
          ..writeln('        .setOngoing(true)')
          ..writeln(
            '        .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)',
          )
          ..writeln(
            '        // Attach your MediaSession token + square album art:',
          )
          ..writeln('        // .setLargeIcon(albumArtBitmap)')
          ..writeln(
            '        .setStyle(MediaStyle().setShowActionsInCompactView(0, 1, 2))',
          );
      case SukoonDesignerKind.call:
        b
          ..writeln('        .setCategory(NotificationCompat.CATEGORY_CALL)')
          ..writeln('        .setOngoing(true)')
          ..writeln('        // .setFullScreenIntent(callPendingIntent, true)');
      case SukoonDesignerKind.progress:
        final int pct = (draft.progress.clamp(0.0, 1.0) * 100).round();
        b.writeln('        .setProgress(100, $pct, false)');
      case SukoonDesignerKind.bigText:
        b.writeln(
          '        .setStyle(NotificationCompat.BigTextStyle()'
          '.bigText("${_escKotlin(draft.body)}"))',
        );
      case SukoonDesignerKind.bigPicture:
        b
          ..writeln(
            '        // .setLargeIcon(thumbnailBitmap) // square, petal-cropped',
          )
          ..writeln(
            '        .setStyle(NotificationCompat.BigPictureStyle()'
            '.bigPicture(pictureBitmap))',
          );
      case SukoonDesignerKind.messaging:
        b
          ..writeln(
            '        .setStyle(NotificationCompat.MessagingStyle(person)',
          )
          ..writeln(
            '            .addMessage("${_escKotlin(draft.body)}", '
            'System.currentTimeMillis(), person))',
          );
    }

    final List<String> actions =
        draft.kind == SukoonDesignerKind.media && draft.actions.isEmpty
        ? const <String>['السابق', 'إيقاف مؤقت', 'التالي']
        : draft.actions;
    for (int i = 0; i < actions.length && i < 3; i++) {
      b.writeln(
        '        .addAction(0, "${_escKotlin(actions[i])}", '
        'actionPendingIntent($i))',
      );
    }
    b
      ..writeln('    manager.notify(1001, builder.build())')
      ..write('}');
    return b.toString();
  }

  /// iOS Swift: category registration with actions + content with
  /// interruption level and thread grouping. Media drafts also get
  /// the Now Playing / Live Activity starting points.
  static String iosSwift(SukoonNotificationDraft draft) {
    final SukoonChannelSpec channel = draft.channel;
    final List<String> actions =
        draft.kind == SukoonDesignerKind.media && draft.actions.isEmpty
        ? const <String>['السابق', 'إيقاف مؤقت', 'التالي']
        : draft.actions;
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon UI v22 — generated iOS notification')
      ..writeln(
        '// Category "${channel.id}" (${channel.nameAr}), '
        'importance ${draft.importance.labelAr}.',
      )
      ..writeln('import UserNotifications')
      ..writeln()
      ..writeln('func postSukoonNotification() {')
      ..writeln('    let center = UNUserNotificationCenter.current()')
      ..writeln()
      ..writeln('    // 1) Register the category + its actions once.')
      ..writeln('    let actions: [UNNotificationAction] = [');
    for (int i = 0; i < actions.length && i < 3; i++) {
      b.writeln(
        '        UNNotificationAction(identifier: "action_$i", '
        'title: "${_escSwift(actions[i])}", options: []),',
      );
    }
    b
      ..writeln('    ]')
      ..writeln('    let category = UNNotificationCategory(')
      ..writeln('        identifier: "${_escSwift(draft.channelId)}",')
      ..writeln('        actions: actions,')
      ..writeln('        intentIdentifiers: [],')
      ..writeln('        options: []')
      ..writeln('    )')
      ..writeln('    center.setNotificationCategories([category])')
      ..writeln()
      ..writeln('    // 2) Build and schedule the content.')
      ..writeln('    let content = UNMutableNotificationContent()')
      ..writeln('    content.title = "${_escSwift(draft.title)}"')
      ..writeln('    content.body = "${_escSwift(draft.body)}"')
      ..writeln(
        '    content.categoryIdentifier = "${_escSwift(draft.channelId)}"',
      )
      ..writeln(
        '    content.threadIdentifier = "${_escSwift(draft.channelId)}"',
      )
      ..writeln(
        '    content.interruptionLevel = ${_iosInterruption(draft.importance)}',
      );
    if (draft.importance == SukoonNotificationImportance.max) {
      b.writeln(
        '    // .critical needs the Critical Alerts entitlement from Apple.',
      );
    }
    if (draft.kind == SukoonDesignerKind.media) {
      b
        ..writeln()
        ..writeln('    // Media: prefer Now Playing + a Live Activity')
        ..writeln('    // over a plain notification for playback.')
        ..writeln('    // import MediaPlayer')
        ..writeln('    // MPNowPlayingInfoCenter.default().nowPlayingInfo = [')
        ..writeln(
          '    //     MPMediaItemPropertyTitle: "${_escSwift(draft.title)}",',
        )
        ..writeln(
          '    //     MPMediaItemPropertyArtist: "${_escSwift(draft.body)}",',
        )
        ..writeln('    // ]')
        ..writeln('    // Activity<SukoonMediaAttributes>.request(...)')
        ..writeln('    //   // Dynamic Island + lock screen, iOS 16.1+');
    }
    if (draft.kind == SukoonDesignerKind.progress) {
      final int pct = (draft.progress.clamp(0.0, 1.0) * 100).round();
      b.writeln('    content.subtitle = "$pct٪" // progress $pct%');
    }
    b
      ..writeln()
      ..writeln('    let request = UNNotificationRequest(')
      ..writeln('        identifier: "sukoon-${_escSwift(draft.channelId)}",')
      ..writeln('        content: content,')
      ..writeln('        trigger: nil // deliver now')
      ..writeln('    )')
      ..writeln('    center.add(request)')
      ..write('}');
    return b.toString();
  }

  /// Flutter Dart: the draft + channel as Sukoon values, plus the
  /// preview widget that mirrors the system surface in-app.
  static String flutterDart(SukoonNotificationDraft draft) {
    final SukoonChannelSpec channel = draft.channel;
    final String actionsList = draft.actions
        .map((String a) => "'${_escDart(a)}'")
        .join(', ');
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon UI v22 — generated Flutter notification')
      ..writeln(
        '// Channel "${channel.id}" (${channel.nameAr}), '
        'importance ${draft.importance.labelAr} '
        '(Android IMPORTANCE = ${draft.importance.androidValue}).',
      )
      ..writeln(
        'const SukoonNotificationDraft draft = SukoonNotificationDraft(',
      )
      ..writeln('  kind: SukoonDesignerKind.${draft.kind.name},')
      ..writeln("  title: '${_escDart(draft.title)}',")
      ..writeln("  body: '${_escDart(draft.body)}',")
      ..writeln("  appName: '${_escDart(draft.appName)}',")
      ..writeln('  actions: <String>[$actionsList],')
      ..writeln("  channelId: '${_escDart(draft.channelId)}',")
      ..writeln(
        '  importance: SukoonNotificationImportance.${draft.importance.name},',
      )
      ..writeln('  progress: ${draft.progress.toStringAsFixed(2)},')
      ..writeln(');')
      ..writeln()
      ..writeln('// In-app preview mirroring the system surface:')
      ..writeln(draft.toDartCode());
    return b.toString();
  }
}

// ---------------------------------------------------------------------------
// Studio widget
// ---------------------------------------------------------------------------

enum _CodeTab { flutter, kotlin, swift }

/// The v22 studio: edit title / body / actions, pick kind, channel
/// and importance, watch the shade preview update, then copy the
/// generated Flutter, Android Kotlin or iOS Swift code.
///
/// Self-contained local state seeded from [initialDraft]; [onChanged]
/// reports every edit so your app can persist the draft.
class SukoonNotificationStudioV22 extends StatefulWidget {
  const SukoonNotificationStudioV22({
    super.key,
    this.initialDraft = const SukoonNotificationDraft(
      actions: <String>['رد', 'تمّت القراءة'],
    ),
    this.onChanged,
    this.dark = true,
  });

  final SukoonNotificationDraft initialDraft;
  final ValueChanged<SukoonNotificationDraft>? onChanged;
  final bool dark;

  @override
  State<SukoonNotificationStudioV22> createState() =>
      _SukoonNotificationStudioV22State();
}

class _SukoonNotificationStudioV22State
    extends State<SukoonNotificationStudioV22> {
  late SukoonNotificationDraft _draft;
  late final TextEditingController _title;
  late final TextEditingController _body;
  late final TextEditingController _actions;
  _CodeTab _tab = _CodeTab.flutter;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialDraft;
    _title = TextEditingController(text: _draft.title);
    _body = TextEditingController(text: _draft.body);
    _actions = TextEditingController(text: _draft.actions.join('، '));
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _actions.dispose();
    super.dispose();
  }

  void _update(SukoonNotificationDraft draft) {
    setState(() {
      _draft = draft;
      _copied = false;
    });
    widget.onChanged?.call(draft);
  }

  String get _code => switch (_tab) {
    _CodeTab.flutter => SukoonNativeCodeGenerator.flutterDart(_draft),
    _CodeTab.kotlin => SukoonNativeCodeGenerator.androidKotlin(_draft),
    _CodeTab.swift => SukoonNativeCodeGenerator.iosSwift(_draft),
  };

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    // Self-contained Arabic localizations so TextField works even
    // when the host provides none (same pattern as v21 studio).
    return Localizations(
      locale: const Locale('ar'),
      delegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Material(
        type: MaterialType.transparency,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: _gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'استوديو الإشعارات',
                    style: _style(23, FontWeight.w800, ink),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'صمّم مرة، وانسخ الكود لثلاث منصات',
                style: _style(14, FontWeight.w500, muted),
              ),
              const SizedBox(height: 16),
              _label('المعاينة', ink),
              const SizedBox(height: 8),
              _preview(dark),
              const SizedBox(height: 20),
              _label('النوع', ink),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final SukoonDesignerKind kind
                      in SukoonDesignerKind.values)
                    _chip(
                      label: kind.labelAr,
                      icon: kind.icon,
                      selected: _draft.kind == kind,
                      dark: dark,
                      onTap: () => _update(_draft.copyWith(kind: kind)),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              _field('العنوان', _title, dark, (String v) {
                _update(_draft.copyWith(title: v));
              }),
              const SizedBox(height: 12),
              _field('النص', _body, dark, (String v) {
                _update(_draft.copyWith(body: v));
              }, maxLines: 2),
              const SizedBox(height: 12),
              _field('الإجراءات (افصل بفاصلة)', _actions, dark, (String v) {
                final List<String> actions = v
                    .split(RegExp('[،,]'))
                    .map((String a) => a.trim())
                    .where((String a) => a.isNotEmpty)
                    .take(3)
                    .toList();
                _update(_draft.copyWith(actions: actions));
              }),
              const SizedBox(height: 18),
              _label('القناة', ink),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final SukoonChannelSpec channel
                      in SukoonChannelSpec.presets)
                    _chip(
                      label: channel.nameAr,
                      icon: channel.icon,
                      selected: _draft.channelId == channel.id,
                      dark: dark,
                      onTap: () =>
                          _update(_draft.copyWith(channelId: channel.id)),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              _label('الأهمية', ink),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final SukoonNotificationImportance importance
                      in SukoonNotificationImportance.values)
                    _chip(
                      label: importance.labelAr,
                      selected: _draft.importance == importance,
                      dark: dark,
                      onTap: () =>
                          _update(_draft.copyWith(importance: importance)),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _draft.importance.descriptionAr,
                style: _style(13, FontWeight.w500, muted),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(child: _label('الكود المولَّد', ink)),
                  GestureDetector(
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: _code));
                      if (mounted) setState(() => _copied = true);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _deep,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            _copied ? Icons.check_rounded : Icons.copy_rounded,
                            size: 16,
                            color: _ivory,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _copied ? 'تم النسخ' : 'نسخ',
                            style: _style(13.5, FontWeight.w800, _ivory),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  _tabChip('Flutter', _CodeTab.flutter, dark),
                  const SizedBox(width: 8),
                  _tabChip('Android Kotlin', _CodeTab.kotlin, dark),
                  const SizedBox(width: 8),
                  _tabChip('iOS Swift', _CodeTab.swift, dark),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _island,
                  borderRadius: _petal(24),
                  border: Border.all(color: _ivory.withValues(alpha: 0.08)),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(
                    _code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12.5,
                      height: 1.5,
                      color: Color(0xFFE8E4D2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'الكود نقطة بداية صحيحة — الأذونات وروابط الإجراءات '
                'والصور مسؤولية تطبيقك',
                style: _style(12.5, FontWeight.w500, muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _preview(bool dark) {
    if (_draft.kind == SukoonDesignerKind.media) {
      return SukoonMediaNotificationCard(
        track: _draft.asTrack,
        appName: _draft.appName,
        dark: dark,
        onPlayPause: () {},
        onNext: () {},
        onPrevious: () {},
      );
    }
    return SukoonRichNotificationCard(
      kind: _draft.kind.richKind!,
      title: _draft.title.isEmpty ? 'بدون عنوان' : _draft.title,
      body: _draft.body,
      appName: _draft.appName,
      timeLabel: _draft.timeLabel,
      progress: _draft.kind == SukoonDesignerKind.progress
          ? _draft.progress
          : null,
      actions: _draft.actions,
      dark: dark,
      onAction: (String _) {},
    );
  }

  Widget _label(String text, Color ink) =>
      Text(text, style: _style(16, FontWeight.w800, ink));

  Widget _chip({
    required String label,
    IconData? icon,
    required bool selected,
    required bool dark,
    required VoidCallback onTap,
  }) {
    final Color ink = dark ? _ivory : _inkDark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _deep : ink.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? _gold : ink.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 17, color: selected ? _ivory : ink),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: _style(14, FontWeight.w700, selected ? _ivory : ink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(String label, _CodeTab tab, bool dark) {
    final bool selected = _tab == tab;
    final Color ink = dark ? _ivory : _inkDark;
    return GestureDetector(
      onTap: () => setState(() {
        _tab = tab;
        _copied = false;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _gold : ink.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: _style(13.5, FontWeight.w800, selected ? _inkDark : ink),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    bool dark,
    ValueChanged<String> onChanged, {
    int maxLines = 1,
  }) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.55);
    return _Glass(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(label, style: _style(12.5, FontWeight.w800, muted)),
          Material(
            type: MaterialType.transparency,
            child: TextField(
              controller: controller,
              maxLines: maxLines,
              onChanged: onChanged,
              style: _style(16, FontWeight.w600, ink),
              cursorColor: _gold,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
