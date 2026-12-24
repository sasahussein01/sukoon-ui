// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../text_button.dart';
import '../app/sukoon_app.dart';
import '../layout/sukoon_layout.dart';
import '../media/sukoon_media.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// App-flow kits: ready-made onboarding, paywall, PIN lock and story
/// viewer screens built from Sukoon tokens — petal corners, the golden
/// seed accent, Seed Bloom motion, Arabic RTL first.
///
/// Every string has an Arabic default and can be overridden; every color
/// comes from the active theme, so all six presets (and custom seeds)
/// work unchanged.

// ---------------------------------------------------------------------------
// Onboarding
// ---------------------------------------------------------------------------

/// One page of [SukoonOnboardingKit].
class SukoonOnboardingPage {
  const SukoonOnboardingPage({
    required this.title,
    required this.body,
    this.icon,
    this.lottieAsset,
    this.lottiePackage,
    this.accentColor,
  });

  /// Page headline.
  final String title;

  /// Supporting paragraph under the headline.
  final String body;

  /// Hero icon shown inside the petal medallion (ignored when
  /// [lottieAsset] is set).
  final IconData? icon;

  /// Optional Lottie JSON asset used as the hero instead of [icon].
  final String? lottieAsset;

  /// Package that owns [lottieAsset] (null for your own app assets).
  final String? lottiePackage;

  /// Optional hero tint; defaults to the theme primary.
  final Color? accentColor;
}

/// Swipeable onboarding flow with seed-dot page indicator, skip and a
/// next / get-started call to action.
///
/// ```dart
/// SukoonOnboardingKit(
///   pages: const [
///     SukoonOnboardingPage(
///       title: 'أهلًا بك في سكون',
///       body: 'واجهة هادئة فاخرة لتطبيقك.',
///       icon: Icons.spa_rounded,
///     ),
///   ],
///   onFinished: () => goHome(),
/// )
/// ```
class SukoonOnboardingKit extends StatefulWidget {
  const SukoonOnboardingKit({
    super.key,
    required this.pages,
    this.onFinished,
    this.onSkip,
    this.onPageChanged,
    this.initialPage = 0,
    this.showSkip = true,
    this.skipLabel = 'تخطي',
    this.nextLabel = 'التالي',
    this.getStartedLabel = 'ابدأ الآن',
  }) : assert(pages.length > 0, 'SukoonOnboardingKit needs at least one page');

  /// The onboarding pages, in reading order.
  final List<SukoonOnboardingPage> pages;

  /// Called from the get-started button on the last page.
  final VoidCallback? onFinished;

  /// Called when skip is tapped (defaults to [onFinished]).
  final VoidCallback? onSkip;

  /// Called with the new page index on every swipe / advance.
  final ValueChanged<int>? onPageChanged;

  /// Page shown first.
  final int initialPage;

  /// Whether the skip button is shown (hidden on the last page anyway).
  final bool showSkip;

  /// Skip button label.
  final String skipLabel;

  /// Advance button label on non-final pages.
  final String nextLabel;

  /// Advance button label on the final page.
  final String getStartedLabel;

  @override
  State<SukoonOnboardingKit> createState() => _SukoonOnboardingKitState();
}

class _SukoonOnboardingKitState extends State<SukoonOnboardingKit> {
  late final PageController _controller = PageController(
    initialPage: widget.initialPage.clamp(0, widget.pages.length - 1),
  );
  late int _index = widget.initialPage.clamp(0, widget.pages.length - 1);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _index >= widget.pages.length - 1;

  void _advance() {
    if (_isLast) {
      HapticFeedback.mediumImpact();
      widget.onFinished?.call();
      return;
    }
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    _controller.animateToPage(
      _index + 1,
      duration: reduce ? Duration.zero : SukoonMotion.travel,
      curve: SukoonMotion.travelCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return SafeArea(
      child: Column(
        children: <Widget>[
          SizedBox(
            height: SukoonSpacing.touch,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AnimatedOpacity(
                opacity: widget.showSkip && !_isLast ? 1 : 0,
                duration: reduce ? Duration.zero : SukoonMotion.quick,
                child: TextButton(
                  onPressed: widget.showSkip && !_isLast
                      ? (widget.onSkip ?? widget.onFinished)
                      : null,
                  child: Text(widget.skipLabel),
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.pages.length,
              onPageChanged: (int i) {
                setState(() => _index = i);
                widget.onPageChanged?.call(i);
              },
              itemBuilder: (BuildContext context, int i) =>
                  _OnboardingPageView(page: widget.pages[i]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SukoonSpacing.page,
              SukoonSpacing.md,
              SukoonSpacing.page,
              SukoonSpacing.xl,
            ),
            child: Row(
              children: <Widget>[
                Semantics(
                  label: 'الصفحة ${_index + 1} من ${widget.pages.length}',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int i = 0; i < widget.pages.length; i++)
                        AnimatedContainer(
                          duration: reduce ? Duration.zero : SukoonMotion.bloom,
                          curve: SukoonMotion.bloomCurve,
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          // The active seed dot blooms into a pill.
                          width: i == _index ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? scheme.tertiary
                                : scheme.outline.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.pill,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _advance,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(_isLast ? widget.getStartedLabel : widget.nextLabel),
                      const SizedBox(width: SukoonSpacing.xs),
                      Icon(
                        _isLast
                            ? Icons.check_rounded
                            : (context.isRtl
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.page});

  final SukoonOnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color accent = page.accentColor ?? scheme.primary;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.xxl),
      child: Column(
        children: <Widget>[
          const SizedBox(height: SukoonSpacing.xl),
          if (page.lottieAsset != null)
            SukoonLottie(
              asset: page.lottieAsset!,
              package: page.lottiePackage,
              size: 240,
              repeat: true,
            )
          else
            Container(
              width: 220,
              height: 220,
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    accent.withValues(alpha: 0.20),
                    scheme.tertiaryContainer.withValues(alpha: 0.75),
                  ],
                ),
                shape: const SukoonPetalBorder(radius: 72, seedRadius: 24),
              ),
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: 132,
                    height: 132,
                    decoration: ShapeDecoration(
                      color: scheme.surface.withValues(alpha: 0.72),
                      shape: const SukoonPetalBorder(
                        radius: 46,
                        seedRadius: 16,
                      ),
                    ),
                  ),
                  Icon(page.icon ?? Icons.spa_rounded, size: 72, color: accent),
                  const PositionedDirectional(
                    bottom: 18,
                    start: 18,
                    child: SukoonSeedDot(size: 12),
                  ),
                ],
              ),
            ),
          const SizedBox(height: SukoonSpacing.xxl),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Paywall
// ---------------------------------------------------------------------------

/// One purchasable plan in [SukoonPaywallKit] (monthly, yearly, lifetime…).
class SukoonPlan {
  const SukoonPlan({
    required this.id,
    required this.title,
    required this.priceLabel,
    this.periodLabel,
    this.subtitle,
    this.badge,
    this.isRecommended = false,
  });

  /// Stable identifier handed back through the callbacks.
  final String id;

  /// Plan name, e.g. `سنوي`.
  final String title;

  /// Formatted price, e.g. `٢٩٩ ج.م` or `$29.99` — formatting is yours.
  final String priceLabel;

  /// Billing period, e.g. `/ سنة`. Null for one-time (lifetime) plans.
  final String? periodLabel;

  /// Small supporting line, e.g. `يعادل ٢٥ ج.م شهريًا`.
  final String? subtitle;

  /// Badge text; when null and [isRecommended] is true the paywall's
  /// `bestBadgeLabel` (`الأفضل`) is shown.
  final String? badge;

  /// Highlights the card and shows the best-plan badge.
  final bool isRecommended;
}

/// Subscription paywall: feature checklist, selectable plan cards with a
/// golden «الأفضل» badge, subscribe CTA and restore / terms links.
///
/// Selection is uncontrolled by default; pass [selectedPlanId] together
/// with [onPlanSelected] to control it.
class SukoonPaywallKit extends StatefulWidget {
  const SukoonPaywallKit({
    super.key,
    required this.plans,
    this.features = const <String>[],
    this.title = 'افتح كل مزايا سكون',
    this.subtitle,
    this.initialPlanId,
    this.selectedPlanId,
    this.onPlanSelected,
    this.onSubscribe,
    this.onRestore,
    this.onTerms,
    this.onPrivacy,
    this.ctaLabel = 'اشترك الآن',
    this.restoreLabel = 'استعادة الشراء',
    this.termsLabel = 'الشروط والأحكام',
    this.privacyLabel = 'سياسة الخصوصية',
    this.bestBadgeLabel = 'الأفضل',
    this.footnote,
  }) : assert(plans.length > 0, 'SukoonPaywallKit needs at least one plan');

  /// Plans offered, in display order.
  final List<SukoonPlan> plans;

  /// Premium features shown with golden checks.
  final List<String> features;

  /// Headline.
  final String title;

  /// Optional supporting line under the headline.
  final String? subtitle;

  /// Initially selected plan id (defaults to the recommended / first plan).
  final String? initialPlanId;

  /// Controlled selection; when non-null the parent owns the state.
  final String? selectedPlanId;

  /// Called when the user picks a different plan.
  final ValueChanged<SukoonPlan>? onPlanSelected;

  /// Called with the selected plan when the CTA is tapped.
  final ValueChanged<SukoonPlan>? onSubscribe;

  /// Restore-purchases handler (link hidden when null).
  final VoidCallback? onRestore;

  /// Terms handler (link hidden when null).
  final VoidCallback? onTerms;

  /// Privacy-policy handler (link hidden when null).
  final VoidCallback? onPrivacy;

  /// Subscribe button label.
  final String ctaLabel;

  /// Restore link label.
  final String restoreLabel;

  /// Terms link label.
  final String termsLabel;

  /// Privacy link label.
  final String privacyLabel;

  /// Badge shown on the recommended plan when it has no own badge.
  final String bestBadgeLabel;

  /// Small print under the CTA, e.g. auto-renew disclosure.
  final String? footnote;

  @override
  State<SukoonPaywallKit> createState() => _SukoonPaywallKitState();
}

class _SukoonPaywallKitState extends State<SukoonPaywallKit> {
  late String _selectedId =
      widget.initialPlanId ??
      widget.plans
          .firstWhere(
            (SukoonPlan p) => p.isRecommended,
            orElse: () => widget.plans.first,
          )
          .id;

  SukoonPlan get _selected {
    final String id = widget.selectedPlanId ?? _selectedId;
    return widget.plans.firstWhere(
      (SukoonPlan p) => p.id == id,
      orElse: () => widget.plans.first,
    );
  }

  void _select(SukoonPlan plan) {
    if (plan.id == _selected.id) return;
    HapticFeedback.selectionClick();
    if (widget.selectedPlanId == null) {
      setState(() => _selectedId = plan.id);
    }
    widget.onPlanSelected?.call(plan);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final SukoonPlan selected = _selected;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        SukoonSpacing.page,
        SukoonSpacing.xl,
        SukoonSpacing.page,
        SukoonSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[
                    scheme.primaryContainer,
                    scheme.tertiaryContainer,
                  ],
                ),
                shape: const SukoonPetalBorder(radius: 28, seedRadius: 10),
              ),
              child: Icon(
                Icons.workspace_premium_rounded,
                size: 38,
                color: scheme.tertiary,
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (widget.subtitle != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Text(
              widget.subtitle!,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ],
          if (widget.features.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xl),
            for (final String feature in widget.features)
              Padding(
                padding: const EdgeInsets.only(bottom: SukoonSpacing.sm),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Text(feature, style: context.textTheme.bodyLarge),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: SukoonSpacing.lg),
          for (final SukoonPlan plan in widget.plans) ...<Widget>[
            _PlanCard(
              plan: plan,
              selected: plan.id == selected.id,
              badgeLabel:
                  plan.badge ??
                  (plan.isRecommended ? widget.bestBadgeLabel : null),
              reduceMotion: reduce,
              onTap: () => _select(plan),
            ),
            const SizedBox(height: SukoonSpacing.sm),
          ],
          const SizedBox(height: SukoonSpacing.sm),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: widget.onSubscribe == null
                  ? null
                  : () => widget.onSubscribe!(selected),
              child: Text(widget.ctaLabel),
            ),
          ),
          if (widget.footnote != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Text(
              widget.footnote!,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          if (widget.onRestore != null ||
              widget.onTerms != null ||
              widget.onPrivacy != null)
            Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                if (widget.onRestore != null)
                  TextButton(
                    onPressed: widget.onRestore,
                    child: Text(widget.restoreLabel),
                  ),
                if (widget.onTerms != null)
                  TextButton(
                    onPressed: widget.onTerms,
                    child: Text(widget.termsLabel),
                  ),
                if (widget.onPrivacy != null)
                  TextButton(
                    onPressed: widget.onPrivacy,
                    child: Text(widget.privacyLabel),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.badgeLabel,
    required this.reduceMotion,
    required this.onTap,
  });

  final SukoonPlan plan;
  final bool selected;
  final String? badgeLabel;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${plan.title}، ${plan.priceLabel}'
          '${plan.periodLabel ?? ''}'
          '${badgeLabel == null ? '' : '، $badgeLabel'}',
      child: SukoonPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          padding: const EdgeInsets.all(SukoonSpacing.md),
          decoration: ShapeDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.55)
                : scheme.surfaceContainerLow,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.lg,
              seedRadius: SukoonRadius.xs,
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              // Seed radio: an empty ring that blooms gold when chosen.
              AnimatedContainer(
                duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
                curve: SukoonMotion.bloomCurve,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? scheme.tertiary : Colors.transparent,
                  border: Border.all(
                    color: selected ? scheme.tertiary : scheme.outline,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: scheme.onTertiary,
                      )
                    : null,
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            plan.title,
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (badgeLabel != null) ...<Widget>[
                          const SizedBox(width: SukoonSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.tertiary,
                              borderRadius: BorderRadius.circular(
                                SukoonRadius.pill,
                              ),
                            ),
                            child: Text(
                              badgeLabel!,
                              style: context.textTheme.labelSmall?.copyWith(
                                color: scheme.onTertiary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (plan.subtitle != null)
                      Text(
                        plan.subtitle!,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    plan.priceLabel,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: selected ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                  if (plan.periodLabel != null)
                    Text(
                      plan.periodLabel!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PIN lock
// ---------------------------------------------------------------------------

/// PIN entry screen: seed dots that bloom as digits land, petal keypad,
/// shake-and-clear on error and a biometric slot.
///
/// ```dart
/// SukoonPinLockKit(
///   length: 4,
///   onCompleted: (pin) => verify(pin),
///   onBiometric: () => unlockWithFingerprint(),
///   errorMessage: wrongPin ? 'الرمز غير صحيح، حاول مرة أخرى' : null,
///   shakeSignal: failedAttempts,
/// )
/// ```
///
/// Increment [shakeSignal] (or change [errorMessage] to a new non-null
/// value) after a failed attempt to shake the dots and clear the entry.
class SukoonPinLockKit extends StatefulWidget {
  const SukoonPinLockKit({
    super.key,
    this.length = 4,
    this.onCompleted,
    this.onChanged,
    this.title = 'أدخل رمز الدخول',
    this.subtitle,
    this.errorMessage,
    this.shakeSignal = 0,
    this.biometricButton,
    this.onBiometric,
    this.biometricLabel = 'استخدم البصمة',
    this.deleteLabel = 'حذف',
  }) : assert(length > 0, 'PIN length must be positive');

  /// Number of digits required.
  final int length;

  /// Called with the full PIN once [length] digits are entered.
  final ValueChanged<String>? onCompleted;

  /// Called with the partial PIN on every key press.
  final ValueChanged<String>? onChanged;

  /// Headline above the dots.
  final String title;

  /// Optional supporting line under the headline.
  final String? subtitle;

  /// Error text shown under the dots; changing it to a new non-null
  /// value also triggers the shake-and-clear feedback.
  final String? errorMessage;

  /// Increment to trigger shake-and-clear (e.g. after a wrong PIN).
  final int shakeSignal;

  /// Custom biometric button placed in the keypad's start-bottom slot.
  /// Takes precedence over [onBiometric].
  final Widget? biometricButton;

  /// Convenience biometric handler; renders a fingerprint petal key.
  final VoidCallback? onBiometric;

  /// Semantics label for the biometric key.
  final String biometricLabel;

  /// Semantics label for the backspace key.
  final String deleteLabel;

  @override
  State<SukoonPinLockKit> createState() => _SukoonPinLockKitState();
}

class _SukoonPinLockKitState extends State<SukoonPinLockKit>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(SukoonPinLockKit oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool newError =
        widget.errorMessage != null &&
        widget.errorMessage != oldWidget.errorMessage;
    if (newError || widget.shakeSignal != oldWidget.shakeSignal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fail();
      });
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _fail() {
    HapticFeedback.heavyImpact();
    if (_pin.isNotEmpty) {
      setState(() => _pin = '');
      widget.onChanged?.call(_pin);
    }
    if (!MediaQuery.disableAnimationsOf(context)) {
      _shake.forward(from: 0);
    }
  }

  void _digit(String digit) {
    if (_pin.length >= widget.length) return;
    setState(() => _pin += digit);
    widget.onChanged?.call(_pin);
    if (_pin.length == widget.length) {
      HapticFeedback.mediumImpact();
      widget.onCompleted?.call(_pin);
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
    widget.onChanged?.call(_pin);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.page),
        child: Column(
          children: <Widget>[
            const SizedBox(height: SukoonSpacing.xxl),
            Container(
              width: 72,
              height: 72,
              decoration: ShapeDecoration(
                color: scheme.primaryContainer,
                shape: const SukoonPetalBorder(radius: 26, seedRadius: 9),
              ),
              child: Icon(
                Icons.lock_rounded,
                size: 34,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: SukoonSpacing.lg),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: context.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (widget.subtitle != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.xs),
              Text(
                widget.subtitle!,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: SukoonSpacing.xl),
            AnimatedBuilder(
              animation: _shake,
              builder: (BuildContext context, Widget? child) {
                final double t = _shake.value;
                final double dx = reduce
                    ? 0
                    : math.sin(t * math.pi * 4) * 10 * (1 - t);
                return Transform.translate(offset: Offset(dx, 0), child: child);
              },
              child: Semantics(
                label: 'تم إدخال ${_pin.length} من ${widget.length} أرقام',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < widget.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: AnimatedScale(
                          scale: i < _pin.length ? 1.18 : 1,
                          duration: reduce ? Duration.zero : SukoonMotion.bloom,
                          curve: SukoonMotion.bloomCurve,
                          child: AnimatedContainer(
                            duration: reduce
                                ? Duration.zero
                                : SukoonMotion.quick,
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < _pin.length
                                  ? scheme.tertiary
                                  : Colors.transparent,
                              border: Border.all(
                                color: widget.errorMessage != null
                                    ? scheme.error
                                    : (i < _pin.length
                                          ? scheme.tertiary
                                          : scheme.outline),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: AnimatedSwitcher(
                duration: reduce ? Duration.zero : SukoonMotion.quick,
                child: widget.errorMessage == null
                    ? const SizedBox.shrink()
                    : Semantics(
                        liveRegion: true,
                        child: Padding(
                          padding: const EdgeInsets.only(top: SukoonSpacing.sm),
                          child: Text(
                            widget.errorMessage!,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: scheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: SukoonSpacing.md),
            Directionality(
              // Keypads read left-to-right in every locale.
              textDirection: TextDirection.ltr,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Column(
                  children: <Widget>[
                    for (int row = 0; row < 3; row++) ...<Widget>[
                      Row(
                        children: <Widget>[
                          for (int col = 1; col <= 3; col++) ...<Widget>[
                            if (col > 1)
                              const SizedBox(width: SukoonSpacing.sm),
                            Expanded(
                              child: _PinKey(
                                label: '${row * 3 + col}',
                                onTap: () => _digit('${row * 3 + col}'),
                                child: Text('${row * 3 + col}'),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: SukoonSpacing.sm),
                    ],
                    Row(
                      children: <Widget>[
                        Expanded(
                          child:
                              widget.biometricButton ??
                              (widget.onBiometric == null
                                  ? const SizedBox(height: 64)
                                  : _PinKey(
                                      label: widget.biometricLabel,
                                      onTap: widget.onBiometric,
                                      child: Icon(
                                        Icons.fingerprint_rounded,
                                        size: 30,
                                        color: scheme.primary,
                                      ),
                                    )),
                        ),
                        const SizedBox(width: SukoonSpacing.sm),
                        Expanded(
                          child: _PinKey(
                            label: '0',
                            onTap: () => _digit('0'),
                            child: const Text('0'),
                          ),
                        ),
                        const SizedBox(width: SukoonSpacing.sm),
                        Expanded(
                          child: _PinKey(
                            label: widget.deleteLabel,
                            onTap: _backspace,
                            child: Icon(
                              Icons.backspace_outlined,
                              size: 26,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: SukoonSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: SukoonPressable(
        onTap: onTap,
        child: Container(
          height: 64,
          decoration: ShapeDecoration(
            color: scheme.surfaceContainerLow,
            shape: const SukoonPetalBorder(radius: 24, seedRadius: 9),
          ),
          alignment: Alignment.center,
          child: DefaultTextStyle(
            style:
                context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ) ??
                const TextStyle(fontSize: 24),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Story viewer
// ---------------------------------------------------------------------------

/// One story in [SukoonStoryViewer].
class SukoonStory {
  const SukoonStory({
    required this.authorName,
    this.avatarImage,
    this.timeLabel,
    this.caption,
    this.icon,
    this.gradientColors,
    this.duration = const Duration(seconds: 5),
  });

  /// Author name shown in the header.
  final String authorName;

  /// Optional author avatar image (initials petal when null).
  final ImageProvider? avatarImage;

  /// Small time label next to the name, e.g. `قبل ساعتين`.
  final String? timeLabel;

  /// Caption drawn on the default gradient content.
  final String? caption;

  /// Icon drawn on the default gradient content.
  final IconData? icon;

  /// Gradient for the default content; theme-derived when null.
  final List<Color>? gradientColors;

  /// How long the story plays before auto-advancing.
  final Duration duration;
}

/// Builds custom content for one story in [SukoonStoryViewer].
typedef SukoonStoryContentBuilder = Widget Function(
  BuildContext context,
  int index,
  SukoonStory story,
);

/// Full-screen story viewer: animated progress segments, tap zones
/// (reading-start = previous, reading-end = next, so RTL flips
/// naturally), press-and-hold to pause, avatar header and close button.
///
/// Auto-advance pauses under reduced-motion or when [autoPlay] is false;
/// the user then moves with the tap zones.
class SukoonStoryViewer extends StatefulWidget {
  const SukoonStoryViewer({
    super.key,
    required this.stories,
    this.contentBuilder,
    this.initialIndex = 0,
    this.autoPlay = true,
    this.onStoryChanged,
    this.onFinished,
    this.onClose,
    this.closeLabel = 'إغلاق',
    this.previousLabel = 'القصة السابقة',
    this.nextLabel = 'القصة التالية',
  }) : assert(stories.length > 0, 'SukoonStoryViewer needs at least one story');

  /// Stories to play, in order.
  final List<SukoonStory> stories;

  /// Custom content per story; a calm gradient + icon + caption is used
  /// when null.
  final SukoonStoryContentBuilder? contentBuilder;

  /// Story shown first.
  final int initialIndex;

  /// Auto-advance after each story's duration.
  final bool autoPlay;

  /// Called with the new index whenever the story changes.
  final ValueChanged<int>? onStoryChanged;

  /// Called when the last story ends or is tapped past.
  final VoidCallback? onFinished;

  /// Close-button handler (button hidden when null).
  final VoidCallback? onClose;

  /// Semantics label for the close button.
  final String closeLabel;

  /// Semantics label for the previous tap zone.
  final String previousLabel;

  /// Semantics label for the next tap zone.
  final String nextLabel;

  @override
  State<SukoonStoryViewer> createState() => _SukoonStoryViewerState();
}

class _SukoonStoryViewerState extends State<SukoonStoryViewer>
    with SingleTickerProviderStateMixin {
  late int _index = widget.initialIndex.clamp(0, widget.stories.length - 1);
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: widget.stories[_index].duration,
  );
  bool _held = false;

  @override
  void initState() {
    super.initState();
    _progress.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) _next();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  bool get _canAutoPlay =>
      widget.autoPlay && !MediaQuery.disableAnimationsOf(context);

  void _play() {
    if (!mounted || _held || !_canAutoPlay) return;
    _progress.forward();
  }

  void _goTo(int index) {
    if (index < 0) {
      _progress.value = 0;
      _play();
      return;
    }
    if (index >= widget.stories.length) {
      _progress.stop();
      widget.onFinished?.call();
      return;
    }
    setState(() => _index = index);
    widget.onStoryChanged?.call(index);
    _progress
      ..stop()
      ..duration = widget.stories[index].duration
      ..value = 0;
    _play();
  }

  void _next() => _goTo(_index + 1);
  void _previous() => _goTo(_index - 1);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final SukoonStory story = widget.stories[_index];
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Content.
        widget.contentBuilder?.call(context, _index, story) ??
            _DefaultStoryContent(story: story),
        // Legibility scrims for header / caption.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0x66000000),
                  Color(0x00000000),
                  Color(0x00000000),
                  Color(0x59000000),
                ],
                stops: <double>[0, 0.25, 0.75, 1],
              ),
            ),
          ),
        ),
        // Tap zones: first child sits at reading-start, so in RTL the
        // previous zone is on the right and next on the left.
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                button: true,
                label: widget.previousLabel,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _previous,
                  onLongPressStart: (_) {
                    _held = true;
                    _progress.stop();
                  },
                  onLongPressEnd: (_) {
                    _held = false;
                    _play();
                  },
                  onLongPressCancel: () {
                    _held = false;
                    _play();
                  },
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                button: true,
                label: widget.nextLabel,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _next,
                  onLongPressStart: (_) {
                    _held = true;
                    _progress.stop();
                  },
                  onLongPressEnd: (_) {
                    _held = false;
                    _play();
                  },
                  onLongPressCancel: () {
                    _held = false;
                    _play();
                  },
                ),
              ),
            ),
          ],
        ),
        // Header: progress segments + author + close.
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SukoonSpacing.md,
              SukoonSpacing.sm,
              SukoonSpacing.md,
              0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Semantics(
                  label:
                      'القصة ${_index + 1} من ${widget.stories.length}، '
                      '${story.authorName}',
                  child: AnimatedBuilder(
                    animation: _progress,
                    builder: (BuildContext context, Widget? child) {
                      return Row(
                        children: <Widget>[
                          for (int i = 0; i < widget.stories.length; i++)
                            Expanded(
                              child: Container(
                                height: 3.5,
                                margin: EdgeInsetsDirectional.only(
                                  end: i == widget.stories.length - 1 ? 0 : 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                alignment: AlignmentDirectional.centerStart,
                                child: FractionallySizedBox(
                                  heightFactor: 1,
                                  widthFactor: i < _index
                                      ? 1
                                      : (i == _index ? _progress.value : 0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: scheme.tertiary,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  children: <Widget>[
                    SukoonAvatar(
                      name: story.authorName,
                      image: story.avatarImage,
                      size: 40,
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            story.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (story.timeLabel != null)
                            Text(
                              story.timeLabel!,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (widget.onClose != null)
                      IconButton(
                        tooltip: widget.closeLabel,
                        onPressed: widget.onClose,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DefaultStoryContent extends StatelessWidget {
  const _DefaultStoryContent({required this.story});

  final SukoonStory story;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> colors =
        story.gradientColors ??
        <Color>[
          Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.85),
            const Color(0xFF0D1411),
          ),
          scheme.primary,
          Color.alphaBlend(
            scheme.tertiary.withValues(alpha: 0.75),
            scheme.primary,
          ),
        ];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: colors,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(SukoonSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 120,
                height: 120,
                decoration: ShapeDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: const SukoonPetalBorder(radius: 42, seedRadius: 14),
                ),
                child: Icon(
                  story.icon ?? Icons.spa_rounded,
                  size: 56,
                  color: Colors.white,
                ),
              ),
              if (story.caption != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.xl),
                Text(
                  story.caption!,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
