// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../app.dart';
import '../../color_scheme.dart';
import '../../divider.dart';
import '../../global_material_localizations.dart';
import '../../navigation_bar.dart';
import '../../navigation_rail.dart';
import '../../scaffold.dart';
import '../../text_theme.dart';
import '../../theme.dart';
import '../foundation/sukoon_presets.dart';
import '../island/sukoon_island.dart';
import '../sukoon_glass.dart';
import '../sukoon_theme.dart';
import '../sukoon_tokens.dart';
import '../v72/sukoon_edge_v72.dart';

/// The one-liner Sukoon app shell.
///
/// Wraps [MaterialApp] with Sukoon light/dark themes, the chosen color
/// [preset], Arabic-first localization and RTL support:
///
/// ```dart
/// void main() => runApp(const SukoonApp(
///   title: 'تطبيقي',
///   preset: SukoonPreset.sukoon,
///   home: HomePage(),
/// ));
/// ```
///
/// Everything is overridable: pass [theme]/[darkTheme] to take full
/// control, or [seedColor] to generate a theme from any brand color.
class SukoonApp extends StatelessWidget {
  const SukoonApp({
    super.key,
    required this.home,
    this.title = '',
    this.preset = SukoonPreset.sukoon,
    this.seedColor,
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar'),
    this.supportedLocales = const <Locale>[Locale('ar'), Locale('en')],
    this.theme,
    this.darkTheme,
    this.debugShowCheckedModeBanner = false,
    this.builder,
    this.routes = const <String, WidgetBuilder>{},
    this.navigatorKey,
    this.island = false,
    this.edgeToEdge = true,
  });

  /// The first screen of the app.
  final Widget home;

  /// App title (task switcher / window title).
  final String title;

  /// Built-in color preset. Ignored when [seedColor] or [theme] is set.
  final SukoonPreset preset;

  /// Generate the theme from any brand/seed color instead of a preset.
  final Color? seedColor;

  /// Light / dark / system.
  final ThemeMode themeMode;

  /// Default locale. Arabic (RTL) by default.
  final Locale locale;

  /// Supported locales.
  final List<Locale> supportedLocales;

  /// Full custom light theme override.
  final ThemeData? theme;

  /// Full custom dark theme override.
  final ThemeData? darkTheme;

  /// Show the debug banner.
  final bool debugShowCheckedModeBanner;

  /// Optional [MaterialApp.builder].
  final TransitionBuilder? builder;

  /// Named routes.
  final Map<String, WidgetBuilder> routes;

  /// Navigator key.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Enable Sukoon Island (floating morphing notifications) above the app.
  final bool island;

  /// Edge-to-edge by default (v72): transparent status/navigation
  /// bars, content flows behind them, icon brightness follows the
  /// surface. Set false only for a deliberate opaque-bar design.
  final bool edgeToEdge;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      theme:
          theme ??
          (seedColor != null
              ? SukoonTheme.fromSeed(seedColor!)
              : SukoonTheme.light(preset: preset)),
      darkTheme:
          darkTheme ??
          (seedColor != null
              ? SukoonTheme.fromSeed(seedColor!, brightness: Brightness.dark)
              : SukoonTheme.dark(preset: preset)),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (BuildContext context, Widget? child) {
        Widget content = island && child != null
            ? SukoonIslandHost(child: child)
            : child ?? const SizedBox.shrink();
        if (edgeToEdge) {
          content = SukoonEdgeToEdge(
            surface: Theme.of(context).scaffoldBackgroundColor,
            topScrim: false,
            child: content,
          );
        }
        return builder?.call(context, content) ?? content;
      },
      routes: routes,
      navigatorKey: navigatorKey,
      home: home,
    );
  }
}

/// Convenience accessors so screens stay short and readable:
///
/// ```dart
/// Text('مرحبًا', style: context.textTheme.headlineMedium)
/// Container(color: context.colors.primaryContainer)
/// if (context.isTablet) ...
/// ```
extension SukoonContext on BuildContext {
  /// The active [ThemeData].
  ThemeData get theme => Theme.of(this);

  /// The active [ColorScheme] — Sukoon preset colors.
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// Alias matching the Sukoon name.
  ColorScheme get sukoon => colors;

  /// The active [TextTheme].
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Whether the active theme is dark.
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Screen size.
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Phone-sized width (< 600).
  bool get isPhone => screenSize.width < SukoonBreakpoints.compact;

  /// Tablet-sized width (600–1024).
  bool get isTablet =>
      screenSize.width >= SukoonBreakpoints.compact &&
      screenSize.width < SukoonBreakpoints.medium;

  /// Desktop / large width (>= 1024).
  bool get isDesktop => screenSize.width >= SukoonBreakpoints.medium;

  /// Whether the user asked the OS to reduce animations.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);

  /// Whether text direction is right-to-left.
  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}

/// One destination for [SukoonAdaptiveScaffold].
class SukoonDestination {
  const SukoonDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  /// Unselected icon.
  final IconData icon;

  /// Selected icon (defaults to [icon]).
  final IconData? selectedIcon;

  /// Destination label.
  final String label;
}

/// Adaptive app scaffold: floating glass bottom navigation on phones,
/// a navigation rail on tablets and desktop — same code, every size.
///
/// ```dart
/// SukoonAdaptiveScaffold(
///   destinations: const [
///     SukoonDestination(icon: Icons.home_outlined, label: 'الرئيسية'),
///     SukoonDestination(icon: Icons.settings_outlined, label: 'الإعدادات'),
///   ],
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   body: pages[index],
/// )
/// ```
class SukoonAdaptiveScaffold extends StatelessWidget {
  const SukoonAdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.floatingActionButton,
    this.useGlassNav = true,
  });

  /// Navigation destinations.
  final List<SukoonDestination> destinations;

  /// Currently selected destination.
  final int selectedIndex;

  /// Called when a destination is tapped.
  final ValueChanged<int> onDestinationSelected;

  /// Page content.
  final Widget body;

  /// Optional floating action button.
  final Widget? floatingActionButton;

  /// Use the floating liquid-glass bar on phones (signature Sukoon).
  final bool useGlassNav;

  @override
  Widget build(BuildContext context) {
    if (context.isPhone) {
      return Scaffold(
        extendBody: true,
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: useGlassNav
            ? SukoonGlassNavBar(
                selectedIndex: selectedIndex,
                onTabSelected: onDestinationSelected,
                tabs: <lg.GlassTab>[
                  for (final SukoonDestination d in destinations)
                    lg.GlassTab(
                      icon: Icon(d.icon),
                      activeIcon: Icon(d.selectedIcon ?? d.icon),
                      label: d.label,
                    ),
                ],
              )
            : NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: <Widget>[
                  for (final SukoonDestination d in destinations)
                    NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon ?? d.icon),
                      label: d.label,
                    ),
                ],
              ),
      );
    }
    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: Row(
        children: <Widget>[
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            labelType: NavigationRailLabelType.all,
            destinations: <NavigationRailDestination>[
              for (final SukoonDestination d in destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon ?? d.icon),
                  label: Text(d.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Seed Bloom page transition: the new page grows from its seed corner
/// while fading through — Sukoon's signature navigation motion.
///
/// ```dart
/// Navigator.push(context, SukoonBloomRoute(page: DetailsPage()));
/// ```
class SukoonBloomRoute<T> extends PageRouteBuilder<T> {
  SukoonBloomRoute({required Widget page, super.settings})
    : super(
        transitionDuration: SukoonMotion.settle,
        reverseTransitionDuration: SukoonMotion.travel,
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
        ) => page,
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondary,
              Widget child,
            ) {
              if (MediaQuery.disableAnimationsOf(context)) return child;
              final Animation<double> curved = CurvedAnimation(
                parent: animation,
                curve: SukoonMotion.bloomCurve,
                reverseCurve: SukoonMotion.travelCurve,
              );
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0, 0.6),
                ),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
                  alignment: const Alignment(-0.85, 1),
                  child: child,
                ),
              );
            },
      );
}
