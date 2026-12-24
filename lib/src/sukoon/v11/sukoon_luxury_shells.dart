// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// أصداف الفخامة بسطر واحد — Sukoon Luxury Shells (v11): finished,
// luxury phone/web screens with minimal code, so a beginner or an AI
// agent produces a global-company look automatically.

import 'package:flutter/widgets.dart';

import '../../app.dart';
import '../agent/sukoon_agent_app.dart';
import '../app/sukoon_app.dart';
import '../foundation/sukoon_presets.dart';
import 'sukoon_command_palette.dart';
import 'sukoon_devtools.dart';

/// The one-liner luxury app shell.
///
/// ```dart
/// void main() => runApp(const SukoonLuxuryApp(
///   title: 'تطبيقي الفاخر',
///   home: HomePage(),
/// ));
/// ```
///
/// Everything luxury is on by default: island notifications, ⌘K command
/// palette (when [commands] are given), and the DevTools overlay in
/// debug builds (long-press the seed dot in the corner).
class SukoonLuxuryApp extends StatelessWidget {
  const SukoonLuxuryApp({
    super.key,
    required this.home,
    this.title = '',
    this.preset = SukoonPreset.sukoon,
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar'),
    this.commands = const <SukoonCommand>[],
    this.devTools = true,
    this.routes = const <String, WidgetBuilder>{},
  });

  /// The first screen of the app.
  final Widget home;

  /// App title.
  final String title;

  /// Color preset (10 luxury identities, light + dark).
  final SukoonPreset preset;

  /// Light / dark / system.
  final ThemeMode themeMode;

  /// Locale; Arabic RTL by default.
  final Locale locale;

  /// Commands for the ⌘K palette; empty disables the shortcut.
  final List<SukoonCommand> commands;

  /// Show the DevTools overlay in debug builds.
  final bool devTools;

  /// Named routes.
  final Map<String, WidgetBuilder> routes;

  @override
  Widget build(BuildContext context) {
    Widget content = home;
    if (commands.isNotEmpty) {
      content = SukoonCommandPaletteShortcut(
        commands: commands,
        child: content,
      );
    }
    if (devTools) {
      content = SukoonDevToolsOverlay(child: content);
    }
    return SukoonApp(
      title: title,
      preset: preset,
      themeMode: themeMode,
      locale: locale,
      island: true,
      routes: routes,
      home: content,
    );
  }
}

/// Agent app v2 — the v9 [SukoonAgentApp] with the v11 luxury layer:
/// command palette (⌘K) and DevTools overlay wired in.
///
/// ```dart
/// void main() => runApp(const SukoonAgentAppV2(userName: 'أحمد'));
/// ```
class SukoonAgentAppV2 extends StatelessWidget {
  const SukoonAgentAppV2({
    super.key,
    this.title = 'سكون Agent',
    this.userName,
    this.onSend,
    this.commands = const <SukoonCommand>[],
  });

  /// App title.
  final String title;

  /// Greeting name.
  final String? userName;

  /// Backend hook for every user message.
  final ValueChanged<String>? onSend;

  /// Extra ⌘K commands.
  final List<SukoonCommand> commands;

  @override
  Widget build(BuildContext context) {
    final Widget app = SukoonAgentApp(
      title: title,
      userName: userName,
      onSend: onSend,
    );
    if (commands.isEmpty) return app;
    return SukoonCommandPaletteShortcut(commands: commands, child: app);
  }
}
