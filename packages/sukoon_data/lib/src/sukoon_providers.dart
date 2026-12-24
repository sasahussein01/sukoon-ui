// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart' show GoRouter;
import 'package:sukoon_ui/sukoon_ui.dart';

/// مزوّدات سكون — Riverpod state for the Sukoon identity: preset,
/// light/dark mode and the adaptive switches, plus [SukoonRiverpodApp]
/// which wires them into an app shell (with or without go_router).
///
/// ```dart
/// void main() => runApp(
///   SukoonProviders.scope(
///     preset: SukoonPreset.onyxOlive,
///     child: SukoonRiverpodApp(router: router, title: 'تطبيقي'),
///   ),
/// );
///
/// // Anywhere below:
/// final preset = ref.watch(sukoonPresetProvider);
/// ref.read(sukoonPresetProvider.notifier).set(SukoonPreset.ocean);
/// ref.read(sukoonThemeModeProvider.notifier).toggleDark();
/// ref.read(sukoonAdaptiveProvider.notifier).setOneHandMode(true);
/// ```

/// The active color preset.
class SukoonPresetNotifier extends Notifier<SukoonPreset> {
  SukoonPresetNotifier([this._initial = SukoonPreset.sukoon]);

  final SukoonPreset _initial;

  @override
  SukoonPreset build() => _initial;

  void set(SukoonPreset preset) => state = preset;

  /// Advance to the next preset (wraps around) — handy for a
  /// "surprise me" theme button.
  void cycle() {
    const List<SukoonPreset> all = SukoonPreset.values;
    state = all[(state.index + 1) % all.length];
  }
}

/// Light / dark / system.
class SukoonThemeModeNotifier extends Notifier<ThemeMode> {
  SukoonThemeModeNotifier([this._initial = ThemeMode.system]);

  final ThemeMode _initial;

  @override
  ThemeMode build() => _initial;

  void set(ThemeMode mode) => state = mode;

  void setDark(bool dark) => state = dark ? ThemeMode.dark : ThemeMode.light;

  /// Flip between explicit light and dark (from system, goes dark
  /// first — the common "tap for night" expectation).
  void toggleDark() =>
      state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
}

/// Immutable snapshot of the adaptive switches, mirrored into the
/// core [SukoonAdaptiveController] so effect widgets keep working.
class SukoonAdaptiveState {
  const SukoonAdaptiveState({
    this.circadianEnabled = true,
    this.oneHandMode = false,
    this.precisionTouchEnabled = true,
    this.batteryOverride,
  });

  final bool circadianEnabled;
  final bool oneHandMode;
  final bool precisionTouchEnabled;

  /// Manual battery percent override (null = trust the platform).
  final int? batteryOverride;

  SukoonAdaptiveState copyWith({
    bool? circadianEnabled,
    bool? oneHandMode,
    bool? precisionTouchEnabled,
    int? batteryOverride,
    bool clearBatteryOverride = false,
  }) {
    return SukoonAdaptiveState(
      circadianEnabled: circadianEnabled ?? this.circadianEnabled,
      oneHandMode: oneHandMode ?? this.oneHandMode,
      precisionTouchEnabled:
          precisionTouchEnabled ?? this.precisionTouchEnabled,
      batteryOverride: clearBatteryOverride
          ? null
          : (batteryOverride ?? this.batteryOverride),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonAdaptiveState &&
      other.circadianEnabled == circadianEnabled &&
      other.oneHandMode == oneHandMode &&
      other.precisionTouchEnabled == precisionTouchEnabled &&
      other.batteryOverride == batteryOverride;

  @override
  int get hashCode => Object.hash(
    circadianEnabled,
    oneHandMode,
    precisionTouchEnabled,
    batteryOverride,
  );
}

/// Owns the core [SukoonAdaptiveController] and keeps the Riverpod
/// snapshot and the controller in sync both ways.
class SukoonAdaptiveNotifier extends Notifier<SukoonAdaptiveState> {
  SukoonAdaptiveNotifier([this._initial = const SukoonAdaptiveState()]);

  final SukoonAdaptiveState _initial;
  SukoonAdaptiveController? _controller;
  bool _disposeRegistered = false;
  bool _syncing = false;

  /// The live core controller (created on first build). Publish it
  /// with [SukoonAdaptiveScope] — [SukoonRiverpodApp] already does.
  SukoonAdaptiveController get controller =>
      _controller ??= SukoonAdaptiveController(
        circadianEnabled: _initial.circadianEnabled,
        oneHandMode: _initial.oneHandMode,
        precisionTouchEnabled: _initial.precisionTouchEnabled,
      );

  @override
  SukoonAdaptiveState build() {
    final SukoonAdaptiveController c = controller;
    if (_initial.batteryOverride != null) {
      c.batteryOverride = _initial.batteryOverride;
    }
    c.addListener(_syncFromController);
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() {
        c.removeListener(_syncFromController);
        c.dispose();
      });
    }
    return _snapshotOf(c);
  }

  SukoonAdaptiveState _snapshotOf(SukoonAdaptiveController c) =>
      SukoonAdaptiveState(
        circadianEnabled: c.circadianEnabled,
        oneHandMode: c.oneHandMode,
        precisionTouchEnabled: c.precisionTouchEnabled,
        batteryOverride: c.batteryOverride,
      );

  void _syncFromController() {
    if (_syncing) return;
    final SukoonAdaptiveState next = _snapshotOf(controller);
    if (next != state) state = next;
  }

  void _apply(SukoonAdaptiveState next) {
    _syncing = true;
    try {
      final SukoonAdaptiveController c = controller;
      c.circadianEnabled = next.circadianEnabled;
      c.oneHandMode = next.oneHandMode;
      c.precisionTouchEnabled = next.precisionTouchEnabled;
      c.batteryOverride = next.batteryOverride;
    } finally {
      _syncing = false;
    }
    state = next;
  }

  void setCircadianEnabled(bool value) =>
      _apply(state.copyWith(circadianEnabled: value));

  void setOneHandMode(bool value) => _apply(state.copyWith(oneHandMode: value));

  void setPrecisionTouchEnabled(bool value) =>
      _apply(state.copyWith(precisionTouchEnabled: value));

  /// Override the battery percent (null = trust the platform again).
  void setBatteryOverride(int? percent) => _apply(
    percent == null
        ? state.copyWith(clearBatteryOverride: true)
        : state.copyWith(batteryOverride: percent.clamp(0, 100)),
  );
}

/// The active [SukoonPreset].
final NotifierProvider<SukoonPresetNotifier, SukoonPreset>
sukoonPresetProvider = NotifierProvider<SukoonPresetNotifier, SukoonPreset>(
  SukoonPresetNotifier.new,
  name: 'sukoonPreset',
);

/// Light / dark / system.
final NotifierProvider<SukoonThemeModeNotifier, ThemeMode>
sukoonThemeModeProvider = NotifierProvider<SukoonThemeModeNotifier, ThemeMode>(
  SukoonThemeModeNotifier.new,
  name: 'sukoonThemeMode',
);

/// Adaptive switches snapshot.
final NotifierProvider<SukoonAdaptiveNotifier, SukoonAdaptiveState>
sukoonAdaptiveProvider =
    NotifierProvider<SukoonAdaptiveNotifier, SukoonAdaptiveState>(
      SukoonAdaptiveNotifier.new,
      name: 'sukoonAdaptive',
    );

/// The core [SukoonAdaptiveController] behind [sukoonAdaptiveProvider],
/// for `SukoonAdaptiveScope(controller: …)` and effect widgets.
final Provider<SukoonAdaptiveController> sukoonAdaptiveControllerProvider =
    Provider<SukoonAdaptiveController>(
      (Ref ref) => ref.watch(sukoonAdaptiveProvider.notifier).controller,
      name: 'sukoonAdaptiveController',
    );

/// Light [ThemeData] for the active preset (rebuilds on preset change).
final Provider<ThemeData> sukoonLightThemeProvider = Provider<ThemeData>(
  (Ref ref) => SukoonTheme.light(preset: ref.watch(sukoonPresetProvider)),
  name: 'sukoonLightTheme',
);

/// Dark [ThemeData] for the active preset.
final Provider<ThemeData> sukoonDarkThemeProvider = Provider<ThemeData>(
  (Ref ref) => SukoonTheme.dark(preset: ref.watch(sukoonPresetProvider)),
  name: 'sukoonDarkTheme',
);

/// Whether the explicit mode is dark (system resolves in the app
/// shell; use `context.isDark` for the effective brightness).
final Provider<bool> sukoonIsDarkModeProvider = Provider<bool>(
  (Ref ref) => ref.watch(sukoonThemeModeProvider) == ThemeMode.dark,
  name: 'sukoonIsDarkMode',
);

/// Namespace + scope helper, for callers who prefer one entry point.
abstract final class SukoonProviders {
  static NotifierProvider<SukoonPresetNotifier, SukoonPreset> get preset =>
      sukoonPresetProvider;
  static NotifierProvider<SukoonThemeModeNotifier, ThemeMode> get themeMode =>
      sukoonThemeModeProvider;
  static NotifierProvider<SukoonAdaptiveNotifier, SukoonAdaptiveState>
  get adaptive => sukoonAdaptiveProvider;
  static Provider<SukoonAdaptiveController> get adaptiveController =>
      sukoonAdaptiveControllerProvider;

  /// A [ProviderScope] seeded with initial Sukoon identity values.
  static Widget scope({
    required Widget child,
    SukoonPreset preset = SukoonPreset.sukoon,
    ThemeMode themeMode = ThemeMode.system,
    SukoonAdaptiveState adaptive = const SukoonAdaptiveState(),
    List<Override> overrides = const <Override>[],
  }) {
    return ProviderScope(
      overrides: <Override>[
        sukoonPresetProvider.overrideWith(() => SukoonPresetNotifier(preset)),
        sukoonThemeModeProvider.overrideWith(
          () => SukoonThemeModeNotifier(themeMode),
        ),
        sukoonAdaptiveProvider.overrideWith(
          () => SukoonAdaptiveNotifier(adaptive),
        ),
        ...overrides,
      ],
      child: child,
    );
  }
}

/// تطبيق سكون مع Riverpod — the app shell bridge.
///
/// Watches the preset / theme-mode / adaptive providers and rebuilds
/// the shell when they change. Give it a go_router [router] **or** a
/// plain [home] widget:
///
/// ```dart
/// SukoonRiverpodApp(router: router, title: 'تطبيقي')
/// SukoonRiverpodApp(home: HomePage(), title: 'تطبيقي')
/// ```
///
/// Either way you get Sukoon light/dark themes for the active preset,
/// Arabic-first localization, the Island host (unless [island] is
/// false) and a [SukoonAdaptiveScope] around your screens. Must live
/// under a [ProviderScope] (see [SukoonProviders.scope]).
class SukoonRiverpodApp extends ConsumerWidget {
  const SukoonRiverpodApp({
    super.key,
    this.router,
    this.home,
    this.title = '',
    this.seedColor,
    this.locale = const Locale('ar'),
    this.supportedLocales = const <Locale>[Locale('ar'), Locale('en')],
    this.island = true,
    this.debugShowCheckedModeBanner = false,
    this.builder,
  }) : assert(
         (router == null) != (home == null),
         'مرّر router أو home — واحدًا منهما فقط',
       );

  /// go_router configuration (from [SukoonRouter.create]).
  final GoRouter? router;

  /// Plain home screen, when not using a router.
  final Widget? home;

  final String title;

  /// Generate themes from a seed color instead of the preset.
  final Color? seedColor;

  final Locale locale;
  final List<Locale> supportedLocales;

  /// Enable Sukoon Island above the app.
  final bool island;

  final bool debugShowCheckedModeBanner;

  /// Extra app-level builder, applied inside the adaptive scope.
  final TransitionBuilder? builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SukoonPreset preset = ref.watch(sukoonPresetProvider);
    final ThemeMode themeMode = ref.watch(sukoonThemeModeProvider);
    final SukoonAdaptiveController adaptive = ref.watch(
      sukoonAdaptiveControllerProvider,
    );

    Widget wrap(BuildContext context, Widget? child) {
      Widget content = child ?? const SizedBox.shrink();
      if (builder != null) content = builder!(context, content);
      if (island) content = SukoonIslandHost(child: content);
      return SukoonAdaptiveScope(controller: adaptive, child: content);
    }

    final GoRouter? routerConfig = router;
    if (routerConfig != null) {
      return MaterialApp.router(
        title: title,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        theme: seedColor != null
            ? SukoonTheme.fromSeed(seedColor!)
            : SukoonTheme.light(preset: preset),
        darkTheme: seedColor != null
            ? SukoonTheme.fromSeed(seedColor!, brightness: Brightness.dark)
            : SukoonTheme.dark(preset: preset),
        themeMode: themeMode,
        locale: locale,
        supportedLocales: supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: routerConfig,
        builder: wrap,
      );
    }
    return SukoonApp(
      title: title,
      preset: preset,
      seedColor: seedColor,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: supportedLocales,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      island: false, // wrap() adds the host, inside the adaptive scope.
      builder: wrap,
      home: home!,
    );
  }
}
