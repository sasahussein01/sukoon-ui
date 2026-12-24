// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// ويدجت المصادقة: شاشات سكون الأصلية (دخول/حساب جديد/استعادة)
// مربوطة بأي محوّل باك إند، وبوابة مصادقة (تحميل/دخول/رئيسية)،
// وشارة الوضع التجريبي — عربي RTL أولًا.
// Auth widgets: the core Sukoon auth screens (login / register /
// forgot, via SukoonAuthFlow) wired to any backend adapter, an auth
// gate (loading / login / home), and a demo-mode banner.

import 'package:sukoon_ui/sukoon_ui.dart';

import 'backend_core.dart';

/// Small honest banner shown while an adapter is in demo/failed mode,
/// so nobody mistakes seed data for the real backend. Renders
/// nothing when the adapter is live.
class SukoonBackendModeBanner extends StatelessWidget {
  const SukoonBackendModeBanner({super.key, required this.state});

  final SukoonBackendState state;

  @override
  Widget build(BuildContext context) {
    if (state.isLive) return const SizedBox.shrink();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool failed = state.isFailed;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: failed ? colors.errorContainer : colors.secondaryContainer,
      child: Row(
        children: <Widget>[
          Icon(
            failed ? Icons.error_outline_rounded : Icons.science_rounded,
            size: 18,
            color: failed
                ? colors.onErrorContainer
                : colors.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              state.messageAr.isEmpty
                  ? 'وضع تجريبي — البيانات محلية فقط.'
                  : state.messageAr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: failed
                    ? colors.onErrorContainer
                    : colors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The core Sukoon auth flow (login / register / forgot-password,
/// [SukoonAuthFlow]) wired to a backend [adapter] — Supabase,
/// Firebase, or demo mode, same screens, same Arabic errors.
///
/// ```dart
/// SukoonBackendLoginScreen(
///   adapter: backend,
///   brand: SukoonBrand.firebase, // optional logo tile
///   onSignedIn: (user) => Navigator.of(context).pushReplacement(...),
/// )
/// ```
///
/// In demo mode any well-formed email + 6-character password signs
/// in, and the demo banner says so. Success pops the Sukoon Island;
/// failures show inline in Arabic (never raw vendor text).
class SukoonBackendLoginScreen extends StatefulWidget {
  const SukoonBackendLoginScreen({
    super.key,
    required this.adapter,
    this.brand,
    this.allowAnonymous = false,
    this.showModeBanner = true,
    this.onSignedIn,
    this.onSocial,
  });

  final SukoonAuthAdapter adapter;

  /// Optional brand logo tile above the auth flow (e.g. Firebase).
  final SukoonBrand? brand;

  final bool allowAnonymous;
  final bool showModeBanner;

  /// Called after a successful sign-in/sign-up (the gate usually
  /// handles navigation by itself; this is for standalone use).
  final void Function(SukoonBackendUser user)? onSignedIn;

  /// Social sign-in hook (Google/Apple/…), forwarded to the core
  /// screens. Null hides the social row.
  final void Function(SukoonSocialProvider provider)? onSocial;

  @override
  State<SukoonBackendLoginScreen> createState() =>
      _SukoonBackendLoginScreenState();
}

class _SukoonBackendLoginScreenState extends State<SukoonBackendLoginScreen> {
  bool _busy = false;
  bool _forgotSent = false;
  String? _errorAr;
  String? _noticeAr;

  Future<void> _run(Future<SukoonAuthResult> Function() action) async {
    setState(() {
      _busy = true;
      _errorAr = null;
      _noticeAr = null;
    });
    try {
      final SukoonAuthResult result = await action();
      if (!mounted) return;
      if (result.needsEmailConfirmation || result.user == null) {
        setState(() {
          _noticeAr = result.messageAr.isEmpty
              ? 'افحص بريدك وأكّد الحساب عشان تسجّل دخولك.'
              : result.messageAr;
        });
        return;
      }
      SukoonLogoNotify.show(
        context,
        brand: widget.brand,
        title: result.messageAr.isEmpty
            ? 'أهلًا، ${result.user!.label} 👋'
            : result.messageAr,
        subtitle: widget.adapter.isDemo ? 'وضع تجريبي' : null,
      );
      widget.onSignedIn?.call(result.user!);
    } on SukoonBackendException catch (e) {
      if (mounted) setState(() => _errorAr = e.messageAr);
    } catch (e) {
      if (mounted) {
        setState(() => _errorAr = sukoonArabicAuthError(message: e.toString()));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot(String email) async {
    setState(() {
      _busy = true;
      _errorAr = null;
      _forgotSent = false;
    });
    try {
      await widget.adapter.resetPassword(email);
      if (mounted) setState(() => _forgotSent = true);
    } on SukoonBackendException catch (e) {
      if (mounted) setState(() => _errorAr = e.messageAr);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            if (widget.showModeBanner)
              SukoonBackendModeBanner(state: widget.adapter.state),
            if (widget.brand != null)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: SukoonBrandIcon(
                  widget.brand!,
                  size: 56,
                  variant: SukoonBrandVariant.tile,
                ),
              ),
            if (_errorAr != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: _MessageCard(
                  text: _errorAr!,
                  icon: Icons.error_outline_rounded,
                  background: colors.errorContainer,
                  foreground: colors.onErrorContainer,
                ),
              ),
            if (_noticeAr != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: _MessageCard(
                  text: _noticeAr!,
                  icon: Icons.mark_email_read_rounded,
                  background: colors.secondaryContainer,
                  foreground: colors.onSecondaryContainer,
                ),
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SukoonAuthFlow(
                    loading: _busy,
                    forgotSent: _forgotSent,
                    onLogin: (String email, String password, bool remember) =>
                        _run(
                          () => widget.adapter.signIn(
                            email: email,
                            password: password,
                          ),
                        ),
                    onRegister: (String name, String email, String password) =>
                        _run(
                          () => widget.adapter.signUp(
                            email: email,
                            password: password,
                            displayName: name,
                          ),
                        ),
                    onForgot: _forgot,
                    onSocial: widget.onSocial,
                  ),
                ),
              ),
            ),
            if (widget.allowAnonymous)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextButton(
                  onPressed: _busy
                      ? null
                      : () => _run(widget.adapter.signInAnonymously),
                  child: const Text('الدخول كزائر'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.text,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String text;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// The auth gate: loading → login → home, driven by the adapter's
/// user stream. Works the same for Supabase, Firebase, and demo.
///
/// ```dart
/// SukoonAuthGate(
///   adapter: backend,
///   homeBuilder: (context, user) => HomePage(user: user),
/// )
/// ```
class SukoonAuthGate extends StatefulWidget {
  const SukoonAuthGate({
    super.key,
    required this.adapter,
    required this.homeBuilder,
    this.loginBuilder,
    this.loadingBuilder,
    this.brand,
    this.allowAnonymous = false,
  });

  final SukoonAuthAdapter adapter;

  /// Built when a user is signed in.
  final Widget Function(BuildContext context, SukoonBackendUser user)
  homeBuilder;

  /// Built when signed out. Defaults to [SukoonBackendLoginScreen].
  final WidgetBuilder? loginBuilder;

  /// Built while the first auth state is loading. Defaults to a calm
  /// Sukoon seed + spinner screen.
  final WidgetBuilder? loadingBuilder;

  /// Brand logo for the default login screen.
  final SukoonBrand? brand;

  final bool allowAnonymous;

  @override
  State<SukoonAuthGate> createState() => _SukoonAuthGateState();
}

class _SukoonAuthGateState extends State<SukoonAuthGate> {
  // Cached so rebuilds don't resubscribe (and re-emit) every frame.
  late Stream<SukoonBackendUser?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = widget.adapter.userChanges;
  }

  @override
  void didUpdateWidget(SukoonAuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.adapter != widget.adapter) {
      _stream = widget.adapter.userChanges;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SukoonAuthAdapter adapter = widget.adapter;
    return StreamBuilder<SukoonBackendUser?>(
      stream: _stream,
      initialData: adapter.currentUser,
      builder:
          (BuildContext context, AsyncSnapshot<SukoonBackendUser?> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return widget.loadingBuilder?.call(context) ??
                  const _SukoonAuthLoading();
            }
            if (snapshot.hasError) {
              // Never strand the user on an error screen: show the
              // Arabic reason above the login form.
              return Column(
                children: <Widget>[
                  SukoonBackendModeBanner(
                    state: SukoonBackendState.failed(
                      adapter.provider,
                      messageAr: snapshot.error is SukoonBackendException
                          ? (snapshot.error! as SukoonBackendException)
                                .messageAr
                          : sukoonArabicAuthError(
                              message: snapshot.error.toString(),
                            ),
                    ),
                  ),
                  Expanded(child: _login(context)),
                ],
              );
            }
            final SukoonBackendUser? user = snapshot.data;
            if (user == null) return _login(context);
            return widget.homeBuilder(context, user);
          },
    );
  }

  Widget _login(BuildContext context) {
    return widget.loginBuilder?.call(context) ??
        SukoonBackendLoginScreen(
          adapter: widget.adapter,
          brand: widget.brand,
          allowAnonymous: widget.allowAnonymous,
        );
  }
}

class _SukoonAuthLoading extends StatelessWidget {
  const _SukoonAuthLoading();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SukoonSeedLogo(size: 72),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 14),
            Text(
              'جارٍ تجهيز سكون…',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
