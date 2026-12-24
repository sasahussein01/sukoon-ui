// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// حارس المصادقة — pure auth-redirect logic for [SukoonRouter].
///
/// ```dart
/// final guard = SukoonAuthGuard(
///   isAuthenticated: () => auth.isSignedIn,
///   loginPath: '/login',
///   homePath: '/',
///   publicPaths: {'/login', '/register', '/about'},
/// );
/// guard.redirectFor(Uri.parse('/settings')); // '/login?from=%2Fsettings'
/// ```
///
/// Rules: a signed-out user heading anywhere non-public is sent to
/// [loginPath] with the original location in the `from` query
/// parameter; a signed-in user landing on [loginPath] is sent back to
/// `from` (when it is a safe in-app path) or [homePath]. Everything
/// else passes through untouched.
class SukoonAuthGuard {
  const SukoonAuthGuard({
    required this.isAuthenticated,
    this.loginPath = '/login',
    this.homePath = '/',
    this.publicPaths = const <String>{},
    this.fromParameter = 'from',
  });

  /// Read fresh on every navigation — pair with a `refreshListenable`
  /// on the router so sign-in/out re-evaluates the current location.
  final bool Function() isAuthenticated;

  final String loginPath;
  final String homePath;

  /// Paths reachable while signed out (exact match, or a path nested
  /// under one of them: `/about/team` matches `/about`).
  /// [loginPath] is always public.
  final Set<String> publicPaths;

  /// Query parameter carrying the post-login destination.
  final String fromParameter;

  bool _isPublic(String path) {
    if (path == loginPath) return true;
    for (final String public in publicPaths) {
      if (path == public || path.startsWith('$public/')) return true;
    }
    return false;
  }

  /// A `from` value is only honored when it is an in-app absolute path
  /// (never `//evil.example` or a full URL) and not the login page
  /// itself — no open redirects, no loops. Pure.
  bool isSafeReturnPath(String? from) {
    if (from == null || from.isEmpty) return false;
    if (!from.startsWith('/') || from.startsWith('//')) return false;
    final Uri? uri = Uri.tryParse(from);
    if (uri == null || uri.hasScheme || uri.hasAuthority) return false;
    return uri.path != loginPath;
  }

  /// The redirect target for [location], or null to let it through.
  /// Pure given [isAuthenticated].
  String? redirectFor(Uri location) {
    final String path = location.path.isEmpty ? '/' : location.path;
    if (!isAuthenticated()) {
      if (_isPublic(path)) return null;
      final String from = Uri.encodeQueryComponent(location.toString());
      return '$loginPath?$fromParameter=$from';
    }
    if (path == loginPath) {
      final String? from = location.queryParameters[fromParameter];
      return isSafeReturnPath(from) ? from : homePath;
    }
    return null;
  }

  /// Adapt to go_router's top-level `redirect` signature.
  FutureOr<String?> call(BuildContext context, GoRouterState state) =>
      redirectFor(state.uri);
}

/// One bottom-nav tab of a [SukoonRouter.shell]: its root route plus
/// the pill-nav presentation.
class SukoonShellTab {
  const SukoonShellTab({
    required this.path,
    required this.label,
    required this.icon,
    required this.builder,
    this.selectedIcon,
    this.name,
    this.transition = SukoonPageTransitionKind.fade,
    this.routes = const <RouteBase>[],
  });

  /// Branch root path, e.g. `/` or `/wallet`.
  final String path;

  /// Arabic pill label.
  final String label;

  final IconData icon;
  final IconData? selectedIcon;
  final String? name;

  /// Builds the tab's root screen.
  final GoRouterWidgetBuilder builder;

  /// Transition for the tab root (tabs usually fade; pushed screens
  /// inside a branch keep their own transitions).
  final SukoonPageTransitionKind transition;

  /// Nested routes inside this branch (detail screens, …).
  final List<RouteBase> routes;
}

/// موجّه سكون — go_router factory with Sukoon page transitions, an auth
/// guard and a pill-nav shell.
///
/// ```dart
/// final router = SukoonRouter.create(
///   initialLocation: '/',
///   authGuard: SukoonAuthGuard(isAuthenticated: () => auth.isSignedIn),
///   refreshListenable: auth, // a ChangeNotifier
///   routes: [
///     SukoonRouter.shell(tabs: [
///       SukoonShellTab(path: '/', label: 'الرئيسية',
///           icon: Icons.home_rounded, builder: (_, __) => HomePage()),
///       SukoonShellTab(path: '/wallet', label: 'المحفظة',
///           icon: Icons.wallet_rounded, builder: (_, __) => WalletPage()),
///     ]),
///     SukoonRouter.route(path: '/login', builder: (_, __) => LoginPage()),
///     SukoonRouter.route(
///       path: '/item/:id',
///       transition: SukoonPageTransitionKind.petalMorph,
///       builder: (_, state) => ItemPage(id: state.pathParameters['id']!),
///     ),
///   ],
/// );
/// // Then: SukoonRiverpodApp(router: router, title: 'تطبيقي')
/// ```
abstract final class SukoonRouter {
  /// A [CustomTransitionPage] running the core Sukoon transition for
  /// [kind] (petal morph, slide, …), honoring reduced motion exactly
  /// like `SukoonTransitions.route` does for imperative navigation.
  static CustomTransitionPage<void> page({
    required GoRouterState state,
    required Widget child,
    SukoonPageTransitionKind kind = SukoonPageTransitionKind.slide,
    Duration duration = SukoonMotion.travel,
  }) {
    final PageRouteBuilder<void> route = SukoonTransitions.route<void>(
      kind: kind,
      duration: duration,
      builder: (BuildContext context) => child,
    );
    return CustomTransitionPage<void>(
      key: state.pageKey,
      name: state.name,
      arguments: state.extra,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      child: child,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget pageChild,
          ) => route.buildTransitions(
            context,
            animation,
            secondaryAnimation,
            pageChild,
          ),
    );
  }

  /// A [GoRoute] whose page uses a Sukoon transition.
  static GoRoute route({
    required String path,
    required GoRouterWidgetBuilder builder,
    String? name,
    SukoonPageTransitionKind transition = SukoonPageTransitionKind.slide,
    Duration duration = SukoonMotion.travel,
    List<RouteBase> routes = const <RouteBase>[],
    GoRouterRedirect? redirect,
    GlobalKey<NavigatorState>? parentNavigatorKey,
  }) {
    return GoRoute(
      path: path,
      name: name,
      redirect: redirect,
      parentNavigatorKey: parentNavigatorKey,
      routes: routes,
      pageBuilder: (BuildContext context, GoRouterState state) => page(
        state: state,
        kind: transition,
        duration: duration,
        child: builder(context, state),
      ),
    );
  }

  /// A stateful shell (each tab keeps its own navigation stack) with
  /// [SukoonFloatingPillNav] as the bottom bar. Tapping the current
  /// tab again pops it back to its root.
  static StatefulShellRoute shell({
    required List<SukoonShellTab> tabs,
    bool alwaysShowLabels = false,
  }) {
    assert(tabs.length >= 2, 'التنقّل يحتاج تبويبين على الأقل');
    return StatefulShellRoute.indexedStack(
      branches: <StatefulShellBranch>[
        for (final SukoonShellTab tab in tabs)
          StatefulShellBranch(
            routes: <RouteBase>[
              route(
                path: tab.path,
                name: tab.name,
                transition: tab.transition,
                builder: tab.builder,
                routes: tab.routes,
              ),
            ],
          ),
      ],
      builder:
          (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) {
            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: SukoonFloatingPillNav(
                items: <SukoonPillNavItem>[
                  for (final SukoonShellTab tab in tabs)
                    SukoonPillNavItem(
                      icon: tab.icon,
                      selectedIcon: tab.selectedIcon,
                      label: tab.label,
                    ),
                ],
                selectedIndex: navigationShell.currentIndex,
                alwaysShowLabels: alwaysShowLabels,
                onSelected: (int index) {
                  navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  );
                },
              ),
            );
          },
    );
  }

  /// Build the [GoRouter]. [authGuard] runs before [redirect]; the
  /// default error page is a calm Arabic screen with a way home.
  /// Create the router once (top-level or in `State`), never in build.
  static GoRouter create({
    required List<RouteBase> routes,
    String initialLocation = '/',
    SukoonAuthGuard? authGuard,
    GoRouterRedirect? redirect,
    Listenable? refreshListenable,
    GoRouterWidgetBuilder? errorBuilder,
    List<NavigatorObserver>? observers,
    GlobalKey<NavigatorState>? navigatorKey,
    bool debugLogDiagnostics = false,
    String homePath = '/',
  }) {
    return GoRouter(
      routes: routes,
      initialLocation: initialLocation,
      refreshListenable: refreshListenable,
      observers: observers,
      navigatorKey: navigatorKey,
      debugLogDiagnostics: debugLogDiagnostics,
      errorBuilder:
          errorBuilder ??
          (BuildContext context, GoRouterState state) => SukoonRouteErrorPage(
            location: state.uri.toString(),
            homePath: homePath,
          ),
      redirect: (BuildContext context, GoRouterState state) async {
        final String? guarded = authGuard?.redirectFor(state.uri);
        if (guarded != null) return guarded;
        return redirect?.call(context, state);
      },
    );
  }
}

/// صفحة خطأ هادئة — the default Arabic route-error screen.
class SukoonRouteErrorPage extends StatelessWidget {
  const SukoonRouteErrorPage({
    super.key,
    required this.location,
    this.homePath = '/',
  });

  /// The location that could not be matched.
  final String location;

  /// Where the "back home" button goes.
  final String homePath;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(SukoonSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 72,
                  height: 72,
                  decoration: ShapeDecoration(
                    color: scheme.primaryContainer,
                    shape: const SukoonPetalBorder(radius: 26, seedRadius: 10),
                  ),
                  child: Icon(
                    Icons.explore_off_rounded,
                    size: 34,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: SukoonSpacing.lg),
                Text(
                  'هذه الصفحة غير موجودة',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SukoonSpacing.xs),
                Text(
                  'ربما تغيّر الرابط أو حُذفت الصفحة.\n$location',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SukoonSpacing.lg),
                FilledButton(
                  onPressed: () {
                    try {
                      context.go(homePath);
                    } catch (_) {
                      // No router above us — stay put, stay graceful.
                    }
                  },
                  child: const Text('العودة للرئيسية'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
