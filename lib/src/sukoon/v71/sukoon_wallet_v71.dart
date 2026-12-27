// Sukoon UI v71 — wallet foolproof layer.
//
// A matte deep wallet shell with LOCKED design defaults: spacing,
// type and color come from SukoonFinanceTheme tokens and cannot be
// overridden per-widget — callers pass DATA ONLY (name, balance,
// callbacks, alert text, entries). That is deliberate: an agent (or
// a beginner) who changes only data cannot break the composition.
// Identity: deep olive/ink solid sheets, one vivid lime-sage alert
// band peeking between rounded sheets, gold micro-seed, petal
// corners, Arabic RTL, EGP. No purple, no gradient, no glow.
//
// Wrap the shell in [SukoonCompositionGuard] during development: it audits the
// live tree (one hero, ONE primary, one hue family, no equal card
// stack) and complains loudly in debug when violated.
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../material.dart';
import '../foundation/sukoon_brand_icons.dart';
import '../v28/sukoon_smart_v28.dart' show SukoonQrCode, SukoonQrCodeView;
import '../v70/sukoon_composition_v70.dart' show SukoonBlurredDialogBackdrop;
import 'sukoon_composition_v71.dart'
    show
        SukoonCompositionAuditV2,
        SukoonCompositionInputV2,
        SukoonHeroMarker,
        SukoonPrimaryMarker;
import 'sukoon_finance_v71.dart';

TextStyle _t(double size, FontWeight w, Color c, {double h = 1.4}) => TextStyle(
  fontFamily: 'SukoonArabic',
  fontSize: size,
  fontWeight: w,
  color: c,
  height: h,
  decoration: TextDecoration.none,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// The four wallet actions, in locked order.
enum SukoonWalletAction { receive, send, pay, swap }

/// One-liner wallet home with locked composition. Data-only params:
/// change the words and numbers, never the layout. The vivid sage
/// alert band peeks between the balance sheet and the activity
/// sheet; its white «حماية» shield button is the ONE primary.
class SukoonWalletShell extends StatelessWidget {
  const SukoonWalletShell({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    this.userName = 'أهلًا بيك',
    this.greeting = 'مساء الخير',
    this.balance = 46380,
    this.currency = 'جنيه',
    this.balanceLabel = 'رصيدك الكلي',
    this.alertTitle = 'حسابك محتاج حماية أقوى',
    this.alertBody = 'فعّل التحقق بخطوتين وخلي فلوسك في أمان.',
    this.shieldLabel = 'حماية',
    this.entries = SukoonFinanceSamples.activity,
    this.onAction,
    this.onShield,
    this.onNotifications,
  });

  final SukoonFinanceTheme theme;
  final String userName;
  final String greeting;
  final double balance;
  final String currency;
  final String balanceLabel;
  final String alertTitle;
  final String alertBody;
  final String shieldLabel;
  final List<SukoonActivityEntry> entries;
  final ValueChanged<SukoonWalletAction>? onAction;
  final VoidCallback? onShield;
  final VoidCallback? onNotifications;

  String get _initials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'س';
    return parts.first.characters.first;
  }

  @override
  Widget build(BuildContext context) {
    final th = theme;
    const actions = <(SukoonWalletAction, IconData, String)>[
      (SukoonWalletAction.receive, Icons.south_west, 'استلام'),
      (SukoonWalletAction.send, Icons.north_east, 'إرسال'),
      (SukoonWalletAction.pay, Icons.qr_code_2_outlined, 'دفع'),
      (SukoonWalletAction.swap, Icons.swap_horiz, 'تبديل'),
    ];
    return ColoredBox(
      color: th.background,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Balance sheet (the hero) ──────────────────────
              SukoonHeroMarker(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 34),
                  decoration: BoxDecoration(
                    color: th.surface,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(34),
                      bottomRight: Radius.circular(34),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: th.surfaceRaised,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(7),
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _initials,
                              style: _t(17, FontWeight.w800, th.accent),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  greeting,
                                  style: _t(12.5, FontWeight.w600, th.faint),
                                ),
                                Text(
                                  userName,
                                  style: _t(16, FontWeight.w800, th.ink),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: onNotifications,
                            child: Icon(
                              Icons.notifications_none_outlined,
                              size: 24,
                              color: th.muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: th.seed,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            balanceLabel,
                            style: _t(14, FontWeight.w700, th.muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              SukoonFinanceTheme.formatAmount(balance),
                              style: _t(54, FontWeight.w800, th.ink, h: 1.15),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: th.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              currency,
                              style: _t(14, FontWeight.w800, th.accent),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(child: _actionTile(th, actions[i])),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // ── Vivid sage alert band peeking between sheets ──
              Transform.translate(
                offset: const Offset(0, -18),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.fromLTRB(18, 30, 18, 26),
                  decoration: BoxDecoration(
                    color: th.accent,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 30, color: th.onAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alertTitle,
                              style: _t(15.5, FontWeight.w800, th.onAccent),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              alertBody,
                              style: _t(
                                12.5,
                                FontWeight.w600,
                                th.onAccent.withValues(alpha: 0.78),
                                h: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      SukoonPrimaryMarker(
                        child: Material(
                          color: const Color(0xFFFFFFFF),
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            key: const ValueKey('sukoon-wallet-shield'),
                            borderRadius: BorderRadius.circular(999),
                            onTap: onShield,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 11,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.shield,
                                    size: 17,
                                    color: th.onAccent,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    shieldLabel,
                                    style: _t(14, FontWeight.w800, th.onAccent),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // ── Activity sheet ────────────────────────────────
              Transform.translate(
                offset: const Offset(0, -26),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
                  decoration: BoxDecoration(
                    color: th.background,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(34),
                      topRight: Radius.circular(34),
                    ),
                  ),
                  child: SukoonActivityLedger(theme: th, entries: entries),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionTile(
    SukoonFinanceTheme th,
    (SukoonWalletAction, IconData, String) a,
  ) {
    return Material(
      color: th.surfaceRaised,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(8),
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(20),
      ),
      child: InkWell(
        key: ValueKey('sukoon-wallet-action-${a.$1.name}'),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(8),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        onTap: () => onAction?.call(a.$1),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(a.$2, size: 24, color: th.ink),
              const SizedBox(height: 8),
              Text(a.$3, style: _t(13, FontWeight.w700, th.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pay sheet content: merchant real-logo tile, name, big amount,
/// white QR card (real QR from [SukoonQrCode.encode]), barcode
/// strip, ONE accent confirm, quiet cancel. Show it with
/// [showSukoonWalletPaySheet] over the blurred backdrop.
class SukoonWalletPaySheet extends StatelessWidget {
  const SukoonWalletPaySheet({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.merchantName,
    required this.amount,
    this.brand,
    this.currency = 'جنيه',
    this.qrPayload,
    this.confirmLabel = 'ادفع دلوقتي',
    this.cancelLabel = 'إلغاء',
    this.onConfirm,
    this.onCancel,
  });

  final SukoonFinanceTheme theme;
  final String merchantName;
  final double amount;
  final SukoonBrand? brand;
  final String currency;

  /// Payload encoded into the QR. Defaults to a payment string;
  /// pass your real payment payload in production.
  final String? qrPayload;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  String get _payload =>
      qrPayload ?? 'sukoon-pay:$merchantName:${amount.toStringAsFixed(2)}:EGP';

  @override
  Widget build(BuildContext context) {
    final th = theme;
    final qr = SukoonQrCode.tryEncode(_payload);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
      decoration: BoxDecoration(
        color: th.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(34),
          topRight: Radius.circular(10),
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: th.hairline,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 22),
          if (brand != null)
            SukoonBrandIcon(brand!, size: 58, variant: SukoonBrandVariant.tile)
          else
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: th.surfaceRaised,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(Icons.storefront_outlined, size: 28, color: th.muted),
            ),
          const SizedBox(height: 14),
          Text(
            merchantName,
            style: _t(19, FontWeight.w800, th.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                SukoonFinanceTheme.formatAmount(amount),
                style: _t(42, FontWeight.w800, th.ink, h: 1.15),
              ),
              const SizedBox(width: 8),
              Text(currency, style: _t(16, FontWeight.w700, th.accent)),
            ],
          ),
          const SizedBox(height: 20),
          // White QR card — real encoded QR, quiet zone included.
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(26),
                topRight: Radius.circular(10),
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
            ),
            child: Column(
              children: [
                if (qr != null)
                  SukoonQrCodeView(
                    key: const ValueKey('sukoon-pay-qr'),
                    qr: qr,
                    moduleSize: 5.4,
                    darkColor: const Color(0xFF141A12),
                    lightColor: const Color(0xFFFFFFFF),
                  )
                else
                  const SizedBox(
                    width: 180,
                    height: 180,
                    child: Center(child: Text('الرمز طويل جدًا')),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 210,
                  height: 38,
                  child: CustomPaint(painter: _BarcodePainter(_payload)),
                ),
                const SizedBox(height: 8),
                Text(
                  'امسح الرمز عند الكاشير',
                  style: _t(12, FontWeight.w600, const Color(0xFF5A6650)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SukoonPrimaryMarker(
            child: Material(
              color: th.accent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(8),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: InkWell(
                key: const ValueKey('sukoon-pay-confirm'),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(8),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                onTap: onConfirm,
                child: SizedBox(
                  height: 58,
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      confirmLabel,
                      style: _t(17, FontWeight.w800, th.onAccent),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            key: const ValueKey('sukoon-pay-cancel'),
            onTap: onCancel,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                cancelLabel,
                style: _t(14.5, FontWeight.w700, th.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Deterministic barcode strip derived from the payload (visual
/// companion to the QR; the QR carries the real data).
class _BarcodePainter extends CustomPainter {
  _BarcodePainter(this.payload);
  final String payload;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF141A12);
    var x = 0.0;
    var seed = 0;
    for (final c in payload.codeUnits) {
      seed = (seed * 31 + c) & 0x7fffffff;
    }
    var i = 0;
    while (x < size.width - 3) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final barW = 1.5 + (seed % 4) * 1.1;
      final gap = 1.5 + ((seed >> 8) % 3) * 1.2;
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, barW, size.height), paint);
      }
      x += barW + gap;
      i++;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.payload != payload;
}

/// Shows [SukoonWalletPaySheet] floating over a real blurred backdrop
/// (functional glass). Resolves true on confirm, false/null on
/// cancel/dismiss.
Future<bool?> showSukoonWalletPaySheet(
  BuildContext context, {
  SukoonFinanceTheme theme = SukoonFinanceTheme.deep,
  required String merchantName,
  required double amount,
  SukoonBrand? brand,
  String currency = 'جنيه',
  String? qrPayload,
}) {
  return Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondary) {
        return SukoonBlurredDialogBackdrop(
          onDismiss: () => Navigator.of(context).maybePop(false),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                child: FadeTransition(
                  opacity: animation,
                  child: SukoonWalletPaySheet(
                    theme: theme,
                    merchantName: merchantName,
                    amount: amount,
                    brand: brand,
                    currency: currency,
                    qrPayload: qrPayload,
                    onConfirm: () => Navigator.of(context).pop(true),
                    onCancel: () => Navigator.of(context).pop(false),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Debug-mode composition guard. Wrap a shell/flow; after first
/// layout it audits the LIVE tree with [SukoonCompositionAuditV2]
/// (hero ratio + primary count measured from markers, one hue
/// family, no equal card stack, no gradient/glow/emoji). On
/// violation in debug: a small warning banner over the child, a
/// debugPrint, and — when [assertOnViolation] — a failing assert so
/// the mistake cannot slip through. No-op in release/profile.
class SukoonCompositionGuard extends StatefulWidget {
  const SukoonCompositionGuard({
    super.key,
    required this.child,
    this.input,
    // Dominant saturated color only. Semantic money colors, the
    // gold seed and real brand logos are allowed accents, excluded
    // exactly like the audit documents.
    this.colors = const <Color>[Color(0xFFC8E26A)],
    this.assertOnViolation = true,
    this.enabled = true,
  });

  final Widget child;

  /// Override the declared audit input (tests, custom screens).
  /// When null, hero/primary are measured from the live tree.
  final SukoonCompositionInputV2? input;

  /// Dominant saturated colors for the hue-family check. Exclude
  /// the gold micro-seed and real brand logos (allowed accents).
  final List<Color> colors;

  /// Fail a debug assert on violation (default). Set false to only
  /// show the banner (e.g. while redesigning).
  final bool assertOnViolation;

  final bool enabled;

  @override
  State<SukoonCompositionGuard> createState() => _SukoonCompositionGuardState();
}

class _SukoonCompositionGuardState extends State<SukoonCompositionGuard> {
  List<String> _findings = const [];
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    if (kDebugMode && widget.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _audit());
    }
  }

  void _audit() {
    if (!mounted || _checked) return;
    _checked = true;
    final base =
        widget.input ??
        SukoonCompositionInputV2(
          colors: widget.colors,
          whitespaceRatio: 0.30,
          typeSizes: const [54, 28, 17, 14, 13],
          inputCount: 0,
          chipsCount: 3,
          equalCardStack: 0,
          questionHeadline: true,
          trustRowRealLogos: true,
        );
    final result = widget.input != null
        ? SukoonCompositionAuditV2.audit(base)
        : SukoonCompositionAuditV2.auditTree(context, base: base);
    if (!result.passes) {
      debugPrint(
        'SukoonCompositionGuard: composition audit failed '
        '(score ${result.score}): ${result.findings.join(' · ')}',
      );
      if (mounted) setState(() => _findings = result.findings);
      assert(
        !widget.assertOnViolation,
        'SukoonCompositionGuard: ${result.findings.join(' · ')} — '
        'fix the composition (skills/sukoon-composition/SKILL.md), '
        'do not silence the guard.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode || !widget.enabled || _findings.isEmpty) {
      return widget.child;
    }
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Container(
              key: const ValueKey('sukoon-guard-banner'),
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF8C2B1B),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'SukoonCompositionGuard: ${_findings.join(' · ')}',
                style: _t(
                  12.5,
                  FontWeight.w700,
                  const Color(0xFFFFFFFF),
                  h: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
