// Sukoon UI v71 — dark finance, calm matte deep.
//
// A finance surface in Sukoon identity, not a copy of any reference
// app: solid deep olive/ink surfaces (never an indigo gradient), ONE
// lime-sage accent used sparingly (the primary key, the chart line,
// the gauge arc), gold only as a micro seed, petal corners, Arabic
// RTL first, EGP «جنيه», and semantic green/red reserved strictly
// for money direction. No glow, no aurora, no gradient, no emoji
// icons, no card-in-card stack. Hierarchy is one hero number —
// «آمن للصرف» — and everything below it is a quiet ledger.
//
// (SukoonFinanceBalanceCard / SukoonFinanceActivityKind carry the
// Finance prefix because older kits already export SukoonBalanceCard
// and SukoonActivityKind.)
// Read skills/sukoon-composition/SKILL.md (dark finance recipe)
// before composing a finance screen from these parts.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../material.dart';
import '../foundation/sukoon_brand_icons.dart';

TextStyle _t(double size, FontWeight w, Color c, {double h = 1.4}) => TextStyle(
  fontFamily: 'SukoonArabic',
  fontSize: size,
  fontWeight: w,
  color: c,
  height: h,
  decoration: TextDecoration.none,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Petal corner: three generous corners, one quiet 10px corner.
const _petal = BorderRadius.only(
  topLeft: Radius.circular(26),
  topRight: Radius.circular(10),
  bottomLeft: Radius.circular(26),
  bottomRight: Radius.circular(26),
);

const _petalSmall = BorderRadius.only(
  topLeft: Radius.circular(18),
  topRight: Radius.circular(8),
  bottomLeft: Radius.circular(18),
  bottomRight: Radius.circular(18),
);

/// Design tokens for the Sukoon dark-finance world.
///
/// One deep matte olive/ink family. [accent] (lime-sage) is the only
/// saturated color and is spent sparingly; [positive]/[negative] are
/// semantic money-direction colors, never decoration; [seed] is the
/// gold micro-seed. Every text/background pair meets WCAG AA
/// (≥4.5:1) — verified in tests via [contrastRatio].
class SukoonFinanceTheme {
  const SukoonFinanceTheme({
    this.background = const Color(0xFF0F140E),
    this.surface = const Color(0xFF1A2117),
    this.surfaceRaised = const Color(0xFF232D1F),
    this.hairline = const Color(0xFF2E3A2A),
    this.ink = const Color(0xFFF2F0E4),
    this.muted = const Color(0xFFB7C0AC),
    this.faint = const Color(0xFF93A188),
    this.accent = const Color(0xFFC8E26A),
    this.onAccent = const Color(0xFF1C2607),
    this.positive = const Color(0xFF7BD88F),
    this.negative = const Color(0xFFFF9D8C),
    this.seed = const Color(0xFFD9A441),
  });

  /// The default deep matte world.
  static const SukoonFinanceTheme deep = SukoonFinanceTheme();

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color hairline;

  /// Primary text (warm ivory).
  final Color ink;

  /// Secondary text.
  final Color muted;

  /// Tertiary text / captions. Still AA on [background]/[surface].
  final Color faint;

  /// The one lime-sage accent. Spend it on ONE primary per screen.
  final Color accent;
  final Color onAccent;

  /// Money in / received. Semantic only.
  final Color positive;

  /// Money out / overdue. Semantic only.
  final Color negative;

  /// Gold micro-seed. Dots and marks only, never fills.
  final Color seed;

  /// WCAG contrast ratio between two colors (1..21).
  static double contrastRatio(Color a, Color b) {
    double lum(Color c) {
      double ch(double v) => v <= 0.03928
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4) as double;
      return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
    }

    final la = lum(a);
    final lb = lum(b);
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }

  /// `12345.5` → `12,345.50`; whole amounts drop the decimals.
  static String formatAmount(num value) {
    final negative = value < 0;
    final abs = value.abs();
    final whole = abs.truncate();
    final cents = ((abs - whole) * 100).round();
    final digits = whole.toString();
    final buf = StringBuffer(negative ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    if (cents != 0) buf.write('.${cents.toString().padLeft(2, '0')}');
    return buf.toString();
  }
}

/// The gold micro-seed: a 7px dot, Sukoon's signature mark.
class _Seed extends StatelessWidget {
  const _Seed(this.theme, {this.size = 7});
  final SukoonFinanceTheme theme;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: theme.seed, shape: BoxShape.circle),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.theme, this.label, {required this.fg, this.bg});
  final SukoonFinanceTheme theme;
  final String label;
  final Color fg;
  final Color? bg;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg ?? fg.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      style: _t(11.5, FontWeight.w700, fg, h: 1.3),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(
    this.theme,
    this.title, {
    this.actionLabel,
    this.onAction,
  });
  final SukoonFinanceTheme theme;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        _Seed(theme),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: _t(17, FontWeight.w800, theme.ink))),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: _t(13, FontWeight.w700, theme.muted),
            ),
          ),
      ],
    ),
  );
}

/// The one hero number: «آمن للصرف» — how much can still be spent
/// this period without touching bills, plans or debts. Plain on the
/// deep background (no card, no gradient): label, huge amount,
/// period sub-line, one small delta pill, gold seed.
class SukoonSafeSpendHero extends StatelessWidget {
  const SukoonSafeSpendHero({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.amount,
    this.label = 'آمن للصرف',
    this.periodLabel = 'لحد آخر الشهر، بعد الفواتير والخطة',
    this.deltaLabel,
    this.deltaPositive = true,
    this.currency = 'جنيه',
  });

  final SukoonFinanceTheme theme;
  final double amount;
  final String label;
  final String periodLabel;

  /// e.g. «+١٢٪ عن الشهر اللي فات» — shown as one quiet pill.
  final String? deltaLabel;
  final bool deltaPositive;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label ${SukoonFinanceTheme.formatAmount(amount)} $currency',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Seed(theme),
              const SizedBox(width: 8),
              Text(label, style: _t(15, FontWeight.w700, theme.muted)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  SukoonFinanceTheme.formatAmount(amount),
                  style: _t(58, FontWeight.w800, theme.ink, h: 1.15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(currency, style: _t(18, FontWeight.w700, theme.accent)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(periodLabel, style: _t(13.5, FontWeight.w500, theme.faint)),
              if (deltaLabel != null)
                _Pill(
                  theme,
                  deltaLabel!,
                  fg: deltaPositive ? theme.positive : theme.negative,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Account balance card: name, masked number, balance with an eye
/// toggle (hide/show), and a quiet action row. Solid surface, petal
/// corner — no gradient card, no fake chip art.
class SukoonFinanceBalanceCard extends StatefulWidget {
  const SukoonFinanceBalanceCard({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.accountName,
    required this.maskedNumber,
    required this.balance,
    this.currency = 'جنيه',
    this.initiallyHidden = false,
    this.actions = const ['تحويل', 'شحن', 'كشف'],
    this.onAction,
  });

  final SukoonFinanceTheme theme;
  final String accountName;

  /// e.g. `•••• ٤٨٢١` — already masked by the caller.
  final String maskedNumber;
  final double balance;
  final String currency;
  final bool initiallyHidden;

  /// Quiet text actions (never rival primaries).
  final List<String> actions;
  final ValueChanged<String>? onAction;

  @override
  State<SukoonFinanceBalanceCard> createState() =>
      _SukoonFinanceBalanceCardState();
}

class _SukoonFinanceBalanceCardState extends State<SukoonFinanceBalanceCard> {
  late bool _hidden = widget.initiallyHidden;

  @override
  Widget build(BuildContext context) {
    final th = widget.theme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      decoration: BoxDecoration(color: th.surface, borderRadius: _petal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.accountName,
                  style: _t(15, FontWeight.w700, th.ink),
                ),
              ),
              Text(
                widget.maskedNumber,
                style: _t(13, FontWeight.w500, th.faint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  _hidden
                      ? '••••••'
                      : '${SukoonFinanceTheme.formatAmount(widget.balance)} ${widget.currency}',
                  style: _t(30, FontWeight.w800, th.ink, h: 1.2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Semantics(
                button: true,
                label: _hidden ? 'إظهار الرصيد' : 'إخفاء الرصيد',
                child: GestureDetector(
                  key: const ValueKey('sukoon-balance-eye'),
                  onTap: () => setState(() => _hidden = !_hidden),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      _hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 22,
                      color: th.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: th.hairline),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final a in widget.actions)
                Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onAction?.call(a),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        a,
                        textAlign: TextAlign.center,
                        style: _t(13.5, FontWeight.w700, th.muted),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One upcoming bill/payment tile.
class SukoonUpcomingItem {
  const SukoonUpcomingItem({
    required this.dateLabel,
    required this.title,
    required this.amount,
    this.brand,
    this.icon,
    this.dueLabel,
    this.overdue = false,
  });

  /// e.g. «٥ يناير».
  final String dateLabel;
  final String title;
  final double amount;

  /// Real brand logo when the biller is a known brand.
  final SukoonBrand? brand;

  /// Fallback line icon when there is no brand.
  final IconData? icon;

  /// e.g. «النهاردة» / «بكرة» / «متأخر».
  final String? dueLabel;
  final bool overdue;
}

/// Horizontal rail of upcoming payments: date, logo/icon tile,
/// title, amount, due state. Tiles are solid surface, petal corner.
class SukoonUpcomingTiles extends StatelessWidget {
  const SukoonUpcomingTiles({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.items,
    this.title = 'جاي عليك',
    this.currency = 'جنيه',
    this.onTapItem,
    this.actionLabel,
    this.onAction,
  });

  final SukoonFinanceTheme theme;
  final List<SukoonUpcomingItem> items;
  final String title;
  final String currency;
  final ValueChanged<SukoonUpcomingItem>? onTapItem;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final th = theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(th, title, actionLabel: actionLabel, onAction: onAction),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final it = items[i];
              return GestureDetector(
                onTap: () => onTapItem?.call(it),
                child: Container(
                  width: 150,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: th.surface,
                    borderRadius: _petalSmall,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (it.brand != null)
                            SukoonBrandIcon(
                              it.brand!,
                              size: 34,
                              variant: SukoonBrandVariant.tile,
                            )
                          else
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: th.surfaceRaised,
                                borderRadius: _petalSmall,
                              ),
                              child: Icon(
                                it.icon ?? Icons.receipt_long_outlined,
                                size: 19,
                                color: th.muted,
                              ),
                            ),
                          const SizedBox(width: 8),
                          if (it.dueLabel != null)
                            Flexible(
                              child: _Pill(
                                th,
                                it.dueLabel!,
                                fg: it.overdue ? th.negative : th.muted,
                                bg: it.overdue ? null : th.surfaceRaised,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        it.title,
                        style: _t(14.5, FontWeight.w700, th.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        it.dateLabel,
                        style: _t(12, FontWeight.w500, th.faint),
                      ),
                      const Spacer(),
                      Text(
                        '${SukoonFinanceTheme.formatAmount(it.amount)} $currency',
                        style: _t(15.5, FontWeight.w800, th.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Direction of an owed entry: money owed TO you (ليك) or BY you (عليك).
enum SukoonOwedDirection { toMe, byMe }

/// Settlement state of an owed entry.
enum SukoonOwedStatus { due, received, paid }

/// One money-owed row.
class SukoonOwedEntry {
  const SukoonOwedEntry({
    required this.name,
    required this.amount,
    required this.direction,
    this.status = SukoonOwedStatus.due,
    this.note,
  });

  final String name;
  final double amount;
  final SukoonOwedDirection direction;
  final SukoonOwedStatus status;

  /// e.g. «عشا الجمعة».
  final String? note;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '؟';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}${parts[1].characters.first}';
  }
}

/// Money-owed ledger: avatar initials, name, ليك/عليك direction,
/// semantic-colored amount, status pill (تم الاستلام / مدفوع /
/// مستحق), and quiet تذكير / تم الاستلام actions on due rows.
/// Editorial rows with hairlines — not a card stack.
class SukoonOwedLedger extends StatelessWidget {
  const SukoonOwedLedger({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.entries,
    this.title = 'فلوس بينك وبين الناس',
    this.currency = 'جنيه',
    this.onRemind,
    this.onMarkReceived,
    this.onMarkPaid,
  });

  final SukoonFinanceTheme theme;
  final List<SukoonOwedEntry> entries;
  final String? title;
  final String currency;
  final ValueChanged<SukoonOwedEntry>? onRemind;
  final ValueChanged<SukoonOwedEntry>? onMarkReceived;
  final ValueChanged<SukoonOwedEntry>? onMarkPaid;

  (String, Color) _status(SukoonOwedEntry e) => switch (e.status) {
    SukoonOwedStatus.received => ('تم الاستلام', theme.positive),
    SukoonOwedStatus.paid => ('مدفوع', theme.muted),
    SukoonOwedStatus.due => ('مستحق', theme.seed),
  };

  @override
  Widget build(BuildContext context) {
    final th = theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) _SectionTitle(th, title!),
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) Container(height: 1, color: th.hairline),
          _row(entries[i]),
        ],
      ],
    );
  }

  Widget _row(SukoonOwedEntry e) {
    final th = theme;
    final toMe = e.direction == SukoonOwedDirection.toMe;
    final (statusLabel, statusColor) = _status(e);
    final settled = e.status != SukoonOwedStatus.due;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: th.surfaceRaised,
              borderRadius: _petalSmall,
            ),
            alignment: Alignment.center,
            child: Text(e.initials, style: _t(15, FontWeight.w800, th.muted)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  style: _t(15.5, FontWeight.w700, th.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  e.note == null
                      ? (toMe ? 'ليك عنده' : 'عليك ليه')
                      : '${toMe ? 'ليك' : 'عليك'} · ${e.note}',
                  style: _t(12.5, FontWeight.w500, th.faint),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!settled) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _quietAction('تذكير', () => onRemind?.call(e)),
                      _quietAction(
                        toMe ? 'تم الاستلام' : 'دفعت',
                        () => toMe
                            ? onMarkReceived?.call(e)
                            : onMarkPaid?.call(e),
                        emphasized: true,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${toMe ? '+' : '-'}${SukoonFinanceTheme.formatAmount(e.amount)}',
                style: _t(
                  16,
                  FontWeight.w800,
                  settled ? th.muted : (toMe ? th.positive : th.negative),
                ),
              ),
              const SizedBox(height: 5),
              _Pill(th, statusLabel, fg: statusColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quietAction(
    String label,
    VoidCallback onTap, {
    bool emphasized = false,
  }) {
    final th = theme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: emphasized ? th.surfaceRaised : Colors.transparent,
          border: Border.all(color: th.hairline),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: _t(12.5, FontWeight.w700, emphasized ? th.ink : th.muted),
        ),
      ),
    );
  }
}

/// Painted arc gauge for a savings/plan goal: «خطة الادخار».
/// Ticks around a 240° arc, accent progress stroke, gold seed at the
/// tip, center amount + percent. [progress] is clamped 0..1;
/// [staticProgress] (or reduced motion) renders without animation.
class SukoonArcGauge extends StatefulWidget {
  const SukoonArcGauge({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.progress,
    required this.centerLabel,
    this.title = 'خطة الادخار',
    this.subLabel,
    this.staticProgress = false,
    this.size = 230,
  });

  final SukoonFinanceTheme theme;

  /// 0..1 (clamped).
  final double progress;

  /// e.g. «18,400 جنيه».
  final String centerLabel;
  final String title;
  final String? subLabel;

  /// Render the final arc immediately (goldens, previews).
  final bool staticProgress;
  final double size;

  /// Clamped progress actually painted.
  double get clampedProgress => progress.clamp(0.0, 1.0);

  @override
  State<SukoonArcGauge> createState() => _SukoonArcGaugeState();
}

class _SukoonArcGaugeState extends State<SukoonArcGauge>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_controller == null && !widget.staticProgress && !reduced) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100),
      )..forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final th = widget.theme;
    final target = widget.clampedProgress;
    final percent = (target * 100).round();
    Widget gauge(double p) => SizedBox(
      width: widget.size,
      height: widget.size * 0.82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: CustomPaint(painter: _ArcGaugePainter(th, p))),
          Padding(
            padding: EdgeInsets.only(top: widget.size * 0.10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.centerLabel,
                  style: _t(27, FontWeight.w800, th.ink, h: 1.2),
                ),
                const SizedBox(height: 2),
                Text(
                  '$percent٪ من الهدف',
                  style: _t(13, FontWeight.w700, th.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Seed(th),
            const SizedBox(width: 8),
            Text(widget.title, style: _t(17, FontWeight.w800, th.ink)),
          ],
        ),
        const SizedBox(height: 10),
        if (_controller == null)
          gauge(target)
        else
          AnimatedBuilder(
            animation: _controller!,
            builder: (_, _) => gauge(
              target * Curves.easeOutCubic.transform(_controller!.value),
            ),
          ),
        if (widget.subLabel != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.subLabel!,
            style: _t(13, FontWeight.w500, th.faint),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  _ArcGaugePainter(this.theme, this.progress);
  final SukoonFinanceTheme theme;
  final double progress;

  static const _start = math.pi * 0.833; // 150°
  static const _sweep = math.pi * 1.333; // 240°

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    final radius = math.min(size.width, size.height * 1.25) / 2 - 16;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Ticks.
    final tick = Paint()
      ..color = theme.hairline
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i <= 24; i++) {
      final a = _start + _sweep * i / 24;
      final major = i % 6 == 0;
      final r1 = radius + 8;
      final r2 = radius + (major ? 16 : 12);
      canvas.drawLine(
        center + Offset(math.cos(a) * r1, math.sin(a) * r1),
        center + Offset(math.cos(a) * r2, math.sin(a) * r2),
        tick,
      );
    }

    // Track + progress (solid colors only).
    final track = Paint()
      ..color = theme.surfaceRaised
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, _start, _sweep, false, track);

    final p = progress.clamp(0.0, 1.0);
    if (p > 0) {
      final arc = Paint()
        ..color = theme.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, _start, _sweep * p, false, arc);
      // Gold seed at the tip.
      final tipAngle = _start + _sweep * p;
      final tip =
          center +
          Offset(math.cos(tipAngle) * radius, math.sin(tipAngle) * radius);
      canvas.drawCircle(tip, 5, Paint()..color = theme.seed);
      canvas.drawCircle(
        tip,
        5,
        Paint()
          ..color = theme.background
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcGaugePainter old) =>
      old.progress != progress || old.theme != theme;
}

/// One subscription row (real brand logo required).
class SukoonSubscription {
  const SukoonSubscription({
    required this.brand,
    required this.name,
    required this.renewalLabel,
    required this.amount,
  });

  final SukoonBrand brand;
  final String name;

  /// e.g. «بيتجدد ١٢ يناير».
  final String renewalLabel;
  final double amount;
}

/// Subscriptions ledger: real brand logos in white petal tiles,
/// renewal date, amount, and an honest monthly total footer.
class SukoonSubscriptionsLedger extends StatelessWidget {
  const SukoonSubscriptionsLedger({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.items,
    this.title = 'اشتراكاتك',
    this.currency = 'جنيه',
    this.totalLabel = 'إجمالي الشهر',
  });

  final SukoonFinanceTheme theme;
  final List<SukoonSubscription> items;
  final String? title;
  final String currency;
  final String totalLabel;

  double get total => items.fold(0, (s, i) => s + i.amount);

  @override
  Widget build(BuildContext context) {
    final th = theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) _SectionTitle(th, title!),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) Container(height: 1, color: th.hairline),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                SukoonBrandIcon(
                  items[i].brand,
                  size: 44,
                  variant: SukoonBrandVariant.tile,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].name,
                        style: _t(15.5, FontWeight.w700, th.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        items[i].renewalLabel,
                        style: _t(12.5, FontWeight.w500, th.faint),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${SukoonFinanceTheme.formatAmount(items[i].amount)} $currency',
                  style: _t(15.5, FontWeight.w800, th.ink),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: th.surface,
            borderRadius: _petalSmall,
          ),
          child: Row(
            children: [
              _Seed(th),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  totalLabel,
                  style: _t(14, FontWeight.w700, th.muted),
                ),
              ),
              Text(
                '${SukoonFinanceTheme.formatAmount(total)} $currency',
                style: _t(16, FontWeight.w800, th.accent),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Money direction of an activity entry.
enum SukoonFinanceActivityKind { income, spend }

/// One activity entry.
class SukoonActivityEntry {
  const SukoonActivityEntry({
    required this.title,
    required this.category,
    required this.amount,
    required this.kind,
    required this.dayLabel,
    this.icon = Icons.receipt_long_outlined,
    this.brand,
  });

  final String title;
  final String category;

  /// Always positive; [kind] carries the direction.
  final double amount;
  final SukoonFinanceActivityKind kind;

  /// Group header, e.g. «النهاردة» / «أمس» / «السبت ٤ يناير».
  final String dayLabel;
  final IconData icon;
  final SukoonBrand? brand;
}

/// Activity ledger: segmented الكل/دخل/صرف filter, month navigation,
/// entries grouped by day with hairlines, semantic amounts, and
/// honest in/out totals for the visible filter.
class SukoonActivityLedger extends StatefulWidget {
  const SukoonActivityLedger({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.entries,
    this.monthLabel = 'يناير ٢٠٢٧',
    this.currency = 'جنيه',
    this.onMonthChanged,
  });

  final SukoonFinanceTheme theme;
  final List<SukoonActivityEntry> entries;
  final String monthLabel;
  final String currency;

  /// -1 previous month, +1 next month.
  final ValueChanged<int>? onMonthChanged;

  @override
  State<SukoonActivityLedger> createState() => _SukoonActivityLedgerState();
}

class _SukoonActivityLedgerState extends State<SukoonActivityLedger> {
  int _filter = 0; // 0 all, 1 income, 2 spend

  List<SukoonActivityEntry> get _visible => widget.entries.where((e) {
    return _filter == 0 ||
        (_filter == 1 && e.kind == SukoonFinanceActivityKind.income) ||
        (_filter == 2 && e.kind == SukoonFinanceActivityKind.spend);
  }).toList();

  @override
  Widget build(BuildContext context) {
    final th = widget.theme;
    final visible = _visible;
    final income = visible
        .where((e) => e.kind == SukoonFinanceActivityKind.income)
        .fold(0.0, (s, e) => s + e.amount);
    final spend = visible
        .where((e) => e.kind == SukoonFinanceActivityKind.spend)
        .fold(0.0, (s, e) => s + e.amount);

    // Group by day, preserving first-seen order.
    final days = <String>[];
    final grouped = <String, List<SukoonActivityEntry>>{};
    for (final e in visible) {
      if (!grouped.containsKey(e.dayLabel)) days.add(e.dayLabel);
      grouped.putIfAbsent(e.dayLabel, () => []).add(e);
    }

    const segments = ['الكل', 'دخل', 'صرف'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              key: const ValueKey('sukoon-month-prev'),
              onTap: () => widget.onMonthChanged?.call(-1),
              child: Icon(Icons.chevron_right, size: 24, color: th.muted),
            ),
            const SizedBox(width: 4),
            Text(widget.monthLabel, style: _t(16, FontWeight.w800, th.ink)),
            const SizedBox(width: 4),
            GestureDetector(
              key: const ValueKey('sukoon-month-next'),
              onTap: () => widget.onMonthChanged?.call(1),
              child: Icon(Icons.chevron_left, size: 24, color: th.muted),
            ),
            const Spacer(),
            Flexible(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                children: [
                  _Pill(
                    th,
                    'دخل +${SukoonFinanceTheme.formatAmount(income)}',
                    fg: th.positive,
                  ),
                  _Pill(
                    th,
                    'صرف -${SukoonFinanceTheme.formatAmount(spend)}',
                    fg: th.negative,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: th.surface,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              for (var i = 0; i < segments.length; i++)
                Expanded(
                  child: GestureDetector(
                    key: ValueKey('sukoon-activity-segment-$i'),
                    onTap: () => setState(() => _filter = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: _filter == i
                            ? th.surfaceRaised
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        segments[i],
                        textAlign: TextAlign.center,
                        style: _t(
                          13.5,
                          FontWeight.w800,
                          _filter == i ? th.ink : th.faint,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: Text(
                'مفيش حركة هنا لسه',
                style: _t(14.5, FontWeight.w600, th.faint),
              ),
            ),
          ),
        for (final day in days) ...[
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 4),
            child: Text(day, style: _t(13, FontWeight.w800, th.faint)),
          ),
          for (var i = 0; i < grouped[day]!.length; i++) ...[
            if (i > 0) Container(height: 1, color: th.hairline),
            _entryRow(grouped[day]![i]),
          ],
        ],
      ],
    );
  }

  Widget _entryRow(SukoonActivityEntry e) {
    final th = widget.theme;
    final income = e.kind == SukoonFinanceActivityKind.income;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          if (e.brand != null)
            SukoonBrandIcon(
              e.brand!,
              size: 44,
              variant: SukoonBrandVariant.tile,
            )
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: th.surface,
                borderRadius: _petalSmall,
              ),
              child: Icon(e.icon, size: 21, color: th.muted),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.title,
                  style: _t(15, FontWeight.w700, th.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(e.category, style: _t(12.5, FontWeight.w500, th.faint)),
              ],
            ),
          ),
          Text(
            '${income ? '+' : '-'}${SukoonFinanceTheme.formatAmount(e.amount)}',
            style: _t(
              15.5,
              FontWeight.w800,
              income ? th.positive : th.negative,
            ),
          ),
        ],
      ),
    );
  }
}

/// Insights line chart: smooth painted line in the one accent, solid
/// low-alpha area tint (never a gradient), highlighted last point
/// with a gold seed, delta pill, Arabic month axis labels.
class SukoonInsightsChart extends StatelessWidget {
  const SukoonInsightsChart({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    required this.values,
    required this.labels,
    this.title = 'صرفك آخر شهور',
    this.deltaLabel,
    this.deltaPositive = true,
    this.height = 190,
  });

  final SukoonFinanceTheme theme;
  final List<double> values;

  /// Axis labels, same length as [values] (Arabic months).
  final List<String> labels;
  final String title;
  final String? deltaLabel;

  /// True when the delta is good news (spend down / savings up).
  final bool deltaPositive;
  final double height;

  @override
  Widget build(BuildContext context) {
    final th = theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Seed(th),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title, style: _t(17, FontWeight.w800, th.ink)),
            ),
            if (deltaLabel != null)
              _Pill(
                th,
                deltaLabel!,
                fg: deltaPositive ? th.positive : th.negative,
              ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: _InsightsPainter(th, values)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Text(
                  labels[i],
                  textAlign: i == 0
                      ? TextAlign.start
                      : (i == labels.length - 1
                            ? TextAlign.end
                            : TextAlign.center),
                  style: _t(
                    11.5,
                    FontWeight.w600,
                    i == labels.length - 1 ? th.ink : th.faint,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _InsightsPainter extends CustomPainter {
  _InsightsPainter(this.theme, this.values);
  final SukoonFinanceTheme theme;
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final span = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;
    const padX = 10.0;
    const padTop = 18.0;
    const padBottom = 10.0;
    final w = size.width - padX * 2;
    final h = size.height - padTop - padBottom;

    // RTL: first month at the right edge, latest at the left.
    Offset point(int i) {
      final x = padX + w * (1 - i / (values.length - 1));
      final y = padTop + h * (1 - (values[i] - minV) / span);
      return Offset(x, y);
    }

    // Hairline grid (3 rows), solid.
    final grid = Paint()
      ..color = theme.hairline
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = padTop + h * i / 2;
      canvas.drawLine(Offset(padX, y), Offset(size.width - padX, y), grid);
    }

    final pts = [for (var i = 0; i < values.length; i++) point(i)];
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i == 0 ? pts[i] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : p2;
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      line.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }

    // Solid low-alpha area tint — explicitly not a gradient.
    final area = Path.from(line)
      ..lineTo(pts.last.dx, size.height - padBottom)
      ..lineTo(pts.first.dx, size.height - padBottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()..color = theme.accent.withValues(alpha: 0.10),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = theme.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Quiet dots; latest point highlighted with gold seed ring.
    for (var i = 0; i < pts.length - 1; i++) {
      canvas.drawCircle(pts[i], 3, Paint()..color = theme.muted);
    }
    canvas.drawCircle(pts.last, 7, Paint()..color = theme.background);
    canvas.drawCircle(
      pts.last,
      7,
      Paint()
        ..color = theme.seed
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawCircle(pts.last, 3.2, Paint()..color = theme.accent);
  }

  @override
  bool shouldRepaint(_InsightsPainter old) =>
      old.values != values || old.theme != theme;
}

/// Keypad-first add-spend composer: big amount display (EGP), date
/// chips (النهاردة / أمس / اختر تاريخ), selectable category chips,
/// numeric keypad (1-9, ., 0, delete) and ONE tall accent «إضافة»
/// key. Working input state; [onSubmit] receives the amount.
class SukoonKeypadComposer extends StatefulWidget {
  const SukoonKeypadComposer({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    this.initialAmount = '',
    this.categories = const ['أكل', 'مواصلات', 'بيت', 'صحة', 'ترفيه', 'أخرى'],
    this.initialCategory = 0,
    this.dateOptions = const ['النهاردة', 'أمس', 'اختر تاريخ'],
    this.currency = 'جنيه',
    this.submitLabel = 'إضافة',
    this.onSubmit,
    this.onCategoryChanged,
    this.onDateChanged,
  });

  final SukoonFinanceTheme theme;

  /// Preset amount text, e.g. `'250'` (goldens / edit mode).
  final String initialAmount;
  final List<String> categories;
  final int initialCategory;
  final List<String> dateOptions;
  final String currency;
  final String submitLabel;

  /// Called with the parsed amount when «إضافة» is tapped.
  final ValueChanged<double>? onSubmit;
  final ValueChanged<String>? onCategoryChanged;
  final ValueChanged<String>? onDateChanged;

  @override
  State<SukoonKeypadComposer> createState() => _SukoonKeypadComposerState();
}

class _SukoonKeypadComposerState extends State<SukoonKeypadComposer> {
  late String _input = widget.initialAmount;
  late int _category = widget.initialCategory;
  int _date = 0;

  double get _amount => double.tryParse(_input) ?? 0;

  void _press(String key) {
    setState(() {
      if (key == '⌫') {
        if (_input.isNotEmpty) {
          _input = _input.substring(0, _input.length - 1);
        }
        return;
      }
      if (key == '.') {
        if (_input.contains('.')) return;
        _input = _input.isEmpty ? '0.' : '$_input.';
        return;
      }
      // Cap: 9 integer digits, 2 decimals — calm, not a calculator.
      final parts = _input.split('.');
      if (parts.length == 2 && parts[1].length >= 2) return;
      if (parts.length == 1 && parts[0].length >= 9) return;
      if (_input == '0') {
        _input = key;
      } else {
        _input = '$_input$key';
      }
    });
  }

  String get _display {
    if (_input.isEmpty) return '0';
    final parts = _input.split('.');
    final whole = int.tryParse(parts[0]) ?? 0;
    final formatted = SukoonFinanceTheme.formatAmount(whole);
    if (parts.length == 1) return formatted;
    return '$formatted.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final th = widget.theme;
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '⌫'],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            _Seed(th),
            const SizedBox(width: 8),
            Text('كام صرفت؟', style: _t(15, FontWeight.w700, th.muted)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                _display,
                key: const ValueKey('sukoon-keypad-amount'),
                style: _t(
                  56,
                  FontWeight.w800,
                  _input.isEmpty ? th.faint : th.ink,
                  h: 1.15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(widget.currency, style: _t(18, FontWeight.w700, th.accent)),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < widget.dateOptions.length; i++)
              _chip(widget.dateOptions[i], _date == i, () {
                setState(() => _date = i);
                widget.onDateChanged?.call(widget.dateOptions[i]);
              }),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < widget.categories.length; i++)
              _chip(widget.categories[i], _category == i, () {
                setState(() => _category = i);
                widget.onCategoryChanged?.call(widget.categories[i]);
              }),
          ],
        ),
        const SizedBox(height: 22),
        // Directionality LTR for the key grid so 1-2-3 reads
        // left-to-right like every phone keypad, tall add key last.
        Directionality(
          textDirection: TextDirection.ltr,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (final row in rows)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              for (final key in row)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    child: _key(key),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 78,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: th.accent,
                      borderRadius: _petalSmall,
                      child: InkWell(
                        key: const ValueKey('sukoon-keypad-submit'),
                        borderRadius: _petalSmall,
                        onTap: () => widget.onSubmit?.call(_amount),
                        child: Center(
                          child: RotatedBox(
                            quarterTurns: 0,
                            child: Text(
                              widget.submitLabel,
                              style: _t(17, FontWeight.w800, th.onAccent),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    final th = widget.theme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? th.surfaceRaised : th.surface,
          border: Border.all(
            color: selected ? th.accent : th.hairline,
            width: selected ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[_Seed(th, size: 6), const SizedBox(width: 7)],
            Text(
              label,
              style: _t(13.5, FontWeight.w700, selected ? th.ink : th.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _key(String key) {
    final th = widget.theme;
    return Material(
      color: th.surface,
      borderRadius: _petalSmall,
      child: InkWell(
        key: ValueKey('sukoon-key-$key'),
        borderRadius: _petalSmall,
        onTap: () => _press(key),
        child: SizedBox(
          height: 62,
          child: Center(
            child: key == '⌫'
                ? Icon(Icons.backspace_outlined, size: 24, color: th.muted)
                : Text(key, style: _t(24, FontWeight.w700, th.ink)),
          ),
        ),
      ),
    );
  }
}

/// Sample finance data for demos/one-liner. Clearly demo numbers —
/// pass real lists to [SukoonFinanceApp] in production.
class SukoonFinanceSamples {
  SukoonFinanceSamples._();

  static const upcoming = <SukoonUpcomingItem>[
    SukoonUpcomingItem(
      dateLabel: '٥ يناير',
      title: 'نتفليكس',
      amount: 240,
      brand: SukoonBrand.netflix,
      dueLabel: 'النهاردة',
    ),
    SukoonUpcomingItem(
      dateLabel: '٧ يناير',
      title: 'كهربا البيت',
      amount: 860,
      icon: Icons.bolt_outlined,
      dueLabel: 'بكرة',
    ),
    SukoonUpcomingItem(
      dateLabel: '١٠ يناير',
      title: 'سبوتيفاي',
      amount: 99,
      brand: SukoonBrand.spotify,
    ),
    SukoonUpcomingItem(
      dateLabel: '١٢ يناير',
      title: 'إيجار',
      amount: 6500,
      icon: Icons.home_outlined,
    ),
  ];

  static const owed = <SukoonOwedEntry>[
    SukoonOwedEntry(
      name: 'أحمد سامي',
      amount: 1200,
      direction: SukoonOwedDirection.toMe,
      note: 'عشا الجمعة',
    ),
    SukoonOwedEntry(
      name: 'سارة محمود',
      amount: 450,
      direction: SukoonOwedDirection.byMe,
      note: 'هدية ماما',
    ),
    SukoonOwedEntry(
      name: 'كريم عادل',
      amount: 800,
      direction: SukoonOwedDirection.toMe,
      status: SukoonOwedStatus.received,
      note: 'تذاكر سينما',
    ),
    SukoonOwedEntry(
      name: 'منى حسن',
      amount: 300,
      direction: SukoonOwedDirection.byMe,
      status: SukoonOwedStatus.paid,
      note: 'قهوة الشغل',
    ),
  ];

  static const subscriptions = <SukoonSubscription>[
    SukoonSubscription(
      brand: SukoonBrand.netflix,
      name: 'نتفليكس',
      renewalLabel: 'بيتجدد ٥ يناير',
      amount: 240,
    ),
    SukoonSubscription(
      brand: SukoonBrand.spotify,
      name: 'سبوتيفاي',
      renewalLabel: 'بيتجدد ١٠ يناير',
      amount: 99,
    ),
    SukoonSubscription(
      brand: SukoonBrand.youtube,
      name: 'يوتيوب بريميوم',
      renewalLabel: 'بيتجدد ١٨ يناير',
      amount: 149,
    ),
    SukoonSubscription(
      brand: SukoonBrand.github,
      name: 'جيت هاب',
      renewalLabel: 'بيتجدد ٢٤ يناير',
      amount: 210,
    ),
  ];

  static const activity = <SukoonActivityEntry>[
    SukoonActivityEntry(
      title: 'مرتب يناير',
      category: 'دخل · تحويل بنكي',
      amount: 28500,
      kind: SukoonFinanceActivityKind.income,
      dayLabel: 'النهاردة',
      icon: Icons.account_balance_outlined,
    ),
    SukoonActivityEntry(
      title: 'سوبر ماركت',
      category: 'أكل · بيت',
      amount: 1240,
      kind: SukoonFinanceActivityKind.spend,
      dayLabel: 'النهاردة',
      icon: Icons.shopping_basket_outlined,
    ),
    SukoonActivityEntry(
      title: 'أوبر',
      category: 'مواصلات',
      amount: 185,
      kind: SukoonFinanceActivityKind.spend,
      dayLabel: 'النهاردة',
      icon: Icons.directions_car_outlined,
    ),
    SukoonActivityEntry(
      title: 'نتفليكس',
      category: 'اشتراكات',
      amount: 240,
      kind: SukoonFinanceActivityKind.spend,
      dayLabel: 'أمس',
      brand: SukoonBrand.netflix,
    ),
    SukoonActivityEntry(
      title: 'أحمد سامي رجّعلك',
      category: 'فلوس بين الناس',
      amount: 800,
      kind: SukoonFinanceActivityKind.income,
      dayLabel: 'أمس',
      icon: Icons.people_outline,
    ),
    SukoonActivityEntry(
      title: 'صيدلية',
      category: 'صحة',
      amount: 420,
      kind: SukoonFinanceActivityKind.spend,
      dayLabel: 'السبت ٤ يناير',
      icon: Icons.local_pharmacy_outlined,
    ),
  ];
}

/// One-liner dark finance app: home (safe-to-spend hero + balance +
/// upcoming + owed), activity ledger, insights (chart + arc gauge +
/// subscriptions), and keypad-first add. Quiet solid dock, one
/// accent, Arabic RTL. Pass real data; defaults are labeled samples.
class SukoonFinanceApp extends StatefulWidget {
  const SukoonFinanceApp({
    super.key,
    this.theme = SukoonFinanceTheme.deep,
    this.appName = 'سكون مالي',
    this.safeToSpend = 8420,
    this.balance = 46380,
    this.accountName = 'حسابك الرئيسي',
    this.maskedNumber = '•••• ٤٨٢١',
    this.upcoming = SukoonFinanceSamples.upcoming,
    this.owed = SukoonFinanceSamples.owed,
    this.subscriptions = SukoonFinanceSamples.subscriptions,
    this.activity = SukoonFinanceSamples.activity,
    this.initialTab = 0,
    this.onAddSpend,
  });

  final SukoonFinanceTheme theme;
  final String appName;
  final double safeToSpend;
  final double balance;
  final String accountName;
  final String maskedNumber;
  final List<SukoonUpcomingItem> upcoming;
  final List<SukoonOwedEntry> owed;
  final List<SukoonSubscription> subscriptions;
  final List<SukoonActivityEntry> activity;

  /// 0 home, 1 activity, 2 insights, 3 add.
  final int initialTab;
  final ValueChanged<double>? onAddSpend;

  @override
  State<SukoonFinanceApp> createState() => _SukoonFinanceAppState();
}

class _SukoonFinanceAppState extends State<SukoonFinanceApp> {
  late int _tab = widget.initialTab.clamp(0, 3);

  @override
  Widget build(BuildContext context) {
    final th = widget.theme;
    final pages = <Widget>[
      _home(th),
      _activityPage(th),
      _insightsPage(th),
      _addPage(th),
    ];
    const tabs = <(IconData, String)>[
      (Icons.home_outlined, 'الرئيسية'),
      (Icons.receipt_long_outlined, 'الحركة'),
      (Icons.insights_outlined, 'نظرة'),
      (Icons.add_circle_outline, 'إضافة'),
    ];
    return ColoredBox(
      color: th.background,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: pages[_tab],
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: th.surface,
                borderRadius: _petal,
              ),
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('sukoon-finance-tab-$i'),
                        onTap: () => setState(() => _tab = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _tab == i
                                ? th.surfaceRaised
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                tabs[i].$1,
                                size: 22,
                                color: _tab == i ? th.accent : th.faint,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                tabs[i].$2,
                                style: _t(
                                  11.5,
                                  FontWeight.w700,
                                  _tab == i ? th.ink : th.faint,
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
          ],
        ),
      ),
    );
  }

  Widget _appRow(SukoonFinanceTheme th) => Row(
    children: [
      _Seed(th, size: 9),
      const SizedBox(width: 9),
      Text(widget.appName, style: _t(18, FontWeight.w800, th.ink)),
      const Spacer(),
      Icon(Icons.notifications_none_outlined, size: 23, color: th.muted),
    ],
  );

  Widget _home(SukoonFinanceTheme th) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _appRow(th),
      const SizedBox(height: 30),
      SukoonSafeSpendHero(
        theme: th,
        amount: widget.safeToSpend,
        deltaLabel: 'أهدى من الشهر اللي فات',
      ),
      const SizedBox(height: 28),
      SukoonFinanceBalanceCard(
        theme: th,
        accountName: widget.accountName,
        maskedNumber: widget.maskedNumber,
        balance: widget.balance,
      ),
      const SizedBox(height: 30),
      SukoonUpcomingTiles(theme: th, items: widget.upcoming),
      const SizedBox(height: 30),
      SukoonOwedLedger(theme: th, entries: widget.owed),
    ],
  );

  Widget _activityPage(SukoonFinanceTheme th) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _appRow(th),
      const SizedBox(height: 26),
      Text('حركة فلوسك', style: _t(28, FontWeight.w800, th.ink, h: 1.25)),
      const SizedBox(height: 20),
      SukoonActivityLedger(theme: th, entries: widget.activity),
    ],
  );

  Widget _insightsPage(SukoonFinanceTheme th) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _appRow(th),
      const SizedBox(height: 26),
      Text('نظرة هادية', style: _t(28, FontWeight.w800, th.ink, h: 1.25)),
      const SizedBox(height: 24),
      SukoonInsightsChart(
        theme: th,
        values: const [14200, 12800, 15100, 11900, 10400, 9200],
        labels: const [
          'أغسطس',
          'سبتمبر',
          'أكتوبر',
          'نوفمبر',
          'ديسمبر',
          'يناير',
        ],
        deltaLabel: 'صرف أقل ٨٪',
      ),
      const SizedBox(height: 34),
      Center(
        child: SukoonArcGauge(
          theme: th,
          progress: 0.62,
          centerLabel: '18,400 جنيه',
          subLabel: 'هدفك ٣٠ ألف لرحلة الصيف · فاضل ١١,٦٠٠',
          staticProgress: true,
        ),
      ),
      const SizedBox(height: 34),
      SukoonSubscriptionsLedger(theme: th, items: widget.subscriptions),
    ],
  );

  Widget _addPage(SukoonFinanceTheme th) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _appRow(th),
      const SizedBox(height: 26),
      SukoonKeypadComposer(theme: th, onSubmit: widget.onAddSpend),
    ],
  );
}
