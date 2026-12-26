// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v17 — flagship kits v2.
///
/// Banking, wallet, health, sleep, learning and social rebuilt at the
/// v16 calm-glass quality bar: photo-wash or sage backdrops, black
/// island headers, petal glass cards, gold seed accents, Arabic RTL,
/// and *no glow anywhere*. Data is simulated by default and every
/// action is a callback, so an app wires its real backend in minutes;
/// each kit also ships as a one-line `*App` shell.
///
/// Sleep is new in v17 (wind-down, island sleep timer, morning report);
/// the others deepen their v15 counterparts with v17 pieces — the
/// audio-reactive island in social/music moments, shared glass
/// transitions from card to detail, and recipe-ready island states.
library;

import 'package:flutter/material.dart' show Colors, Icons;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_identity_v16.dart';
import '../glass/sukoon_glass_refraction.dart';
import '../glass/sukoon_glass_tokens.dart';
import 'sukoon_glass_transitions_v17.dart';
import 'sukoon_island_audio_v17.dart';

// ---------------------------------------------------------------------------
// Shared kit chrome
// ---------------------------------------------------------------------------

class _KitScaffold extends StatelessWidget {
  const _KitScaffold({
    required this.preset,
    required this.island,
    required this.children,
    this.dark = false,
  });

  final SukoonCalmBackdropPresetV16 preset;
  final Widget island;
  final List<Widget> children;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SukoonCalmBackdropV16(
      preset: preset,
      animate: false,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
          children: <Widget>[
            Center(child: island),
            const SizedBox(height: 26),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _IslandPill extends StatelessWidget {
  const _IslandPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 17, color: SukoonGlassColors.goldSoft),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: SukoonGlassColors.inkDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const SukoonGlassSeed(size: 6),
        ],
      ),
    );
  }
}

TextStyle _title(bool dark) => TextStyle(
  fontSize: 27,
  fontWeight: FontWeight.w800,
  color: sukoonGlassInk(dark),
  height: 1.3,
);

TextStyle _sub(bool dark) => TextStyle(
  fontSize: 14.5,
  fontWeight: FontWeight.w500,
  color: sukoonGlassMutedInk(dark),
  height: 1.45,
);

Widget _eyebrow(String text) => Row(
  children: <Widget>[
    const SukoonGlassSeed(size: 7),
    const SizedBox(width: 8),
    Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
        color: SukoonGlassColors.sage,
      ),
    ),
  ],
);

Widget _glassCard({
  required bool dark,
  required Widget child,
  EdgeInsetsGeometry padding = const EdgeInsets.all(18),
  VoidCallback? onTap,
}) {
  return SukoonGlassRefraction(
    petal: true,
    seedDot: true,
    depthLevel: 2,
    tokens: SukoonGlassTokens(dark: dark),
    padding: padding,
    onTap: onTap,
    child: child,
  );
}

Widget _rowTile({
  required bool dark,
  required IconData icon,
  required String title,
  required String subtitle,
  String? trailing,
  VoidCallback? onTap,
}) {
  return _glassCard(
    dark: dark,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    onTap: onTap,
    child: Row(
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: SukoonGlassColors.sage.withValues(alpha: dark ? 0.35 : 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            size: 21,
            color: dark ? SukoonGlassColors.sageSoft : SukoonGlassColors.sage,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: sukoonGlassInk(dark),
                  height: 1.35,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: sukoonGlassMutedInk(dark),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: sukoonGlassInk(dark),
            ),
          ),
      ],
    ),
  );
}

Widget _actionRow(
  bool dark,
  List<(IconData, String)> actions,
  ValueChanged<String>? onTap,
) {
  return Row(
    children: <Widget>[
      for (final (IconData icon, String label) in actions) ...<Widget>[
        Expanded(
          child: _glassCard(
            dark: dark,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: () => onTap?.call(label),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    icon,
                    size: 23,
                    color: dark
                        ? SukoonGlassColors.goldSoft
                        : SukoonGlassColors.sage,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: sukoonGlassInk(dark),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (label != actions.last.$2) const SizedBox(width: 10),
      ],
    ],
  );
}

Widget _progressBar(double value, {bool dark = false}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(99),
    child: Container(
      height: 7,
      color: sukoonGlassInk(dark).withValues(alpha: 0.10),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(color: SukoonGlassColors.sage),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Banking v2
// ---------------------------------------------------------------------------

/// Flagship banking v2: calm balance hero, quick actions, cards and
/// transactions, with a shared-glass jump into the card detail.
class SukoonBankingKitV17 extends StatefulWidget {
  const SukoonBankingKitV17({
    super.key,
    this.balance = '٤٨٬٢٥٠ ج.م',
    this.onActionTap,
    this.onTransactionTap,
  });

  final String balance;
  final ValueChanged<String>? onActionTap;
  final ValueChanged<String>? onTransactionTap;

  @override
  State<SukoonBankingKitV17> createState() => _SukoonBankingKitV17State();
}

class _SukoonBankingKitV17State extends State<SukoonBankingKitV17> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    const bool dark = true;
    return _KitScaffold(
      preset: SukoonCalmBackdropPresetV16.oliveNight,
      dark: dark,
      island: const _IslandPill(
        icon: Icons.account_balance_rounded,
        text: 'حسابك آمن • آخر دخول اليوم',
      ),
      children: <Widget>[
        _eyebrow('البنك'),
        const SizedBox(height: 8),
        Text('مساء الهدوء، أحمد', style: _title(dark)),
        const SizedBox(height: 20),
        SukoonGlassSharedV17(
          tag: 'sukoon-banking-balance',
          dark: dark,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('الرصيد المتاح', style: _sub(dark)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _hidden = !_hidden),
                      child: Icon(
                        _hidden
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 20,
                        color: sukoonGlassMutedInk(dark),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _hidden ? '••••••' : widget.balance,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: sukoonGlassInk(dark),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'زاد ٢٫٤٪ هذا الشهر بهدوء',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: SukoonGlassColors.sageSoft,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _actionRow(dark, const <(IconData, String)>[
          (Icons.send_rounded, 'حوّل'),
          (Icons.qr_code_scanner_rounded, 'ادفع'),
          (Icons.savings_rounded, 'ادّخر'),
          (Icons.receipt_long_rounded, 'فواتير'),
        ], widget.onActionTap),
        const SizedBox(height: 22),
        Text(
          'أحدث الحركات',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: sukoonGlassInk(dark),
          ),
        ),
        const SizedBox(height: 12),
        _rowTile(
          dark: dark,
          icon: Icons.shopping_bag_rounded,
          title: 'متجر الهدوء',
          subtitle: 'اليوم • بطاقة •• ٤٢١٨',
          trailing: '-٣٤٠ ج.م',
          onTap: () => widget.onTransactionTap?.call('متجر الهدوء'),
        ),
        const SizedBox(height: 10),
        _rowTile(
          dark: dark,
          icon: Icons.work_rounded,
          title: 'راتب الشهر',
          subtitle: 'أمس • تحويل وارد',
          trailing: '+١٨٬٠٠٠ ج.م',
          onTap: () => widget.onTransactionTap?.call('راتب الشهر'),
        ),
        const SizedBox(height: 10),
        _rowTile(
          dark: dark,
          icon: Icons.savings_rounded,
          title: 'هدف السفر',
          subtitle: 'ادخار تلقائي أسبوعي',
          trailing: '-٥٠٠ ج.م',
          onTap: () => widget.onTransactionTap?.call('هدف السفر'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Wallet v2
// ---------------------------------------------------------------------------

/// Flagship wallet v2: olive glass balance, assets, earn/rewards.
class SukoonWalletKitV17 extends StatelessWidget {
  const SukoonWalletKitV17({
    super.key,
    this.balance = '\$12,480.20',
    this.onActionTap,
    this.onAssetTap,
  });

  final String balance;
  final ValueChanged<String>? onActionTap;
  final ValueChanged<String>? onAssetTap;

  @override
  Widget build(BuildContext context) {
    const bool dark = true;
    return _KitScaffold(
      preset: SukoonCalmBackdropPresetV16.oliveNight,
      dark: dark,
      island: const _IslandPill(
        icon: Icons.trending_up_rounded,
        text: 'محفظتك +٢٫٤٪ اليوم',
      ),
      children: <Widget>[
        _eyebrow('المحفظة'),
        const SizedBox(height: 8),
        Text('أصولك بهدوء', style: _title(dark)),
        const SizedBox(height: 20),
        _glassCard(
          dark: dark,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('إجمالي الرصيد', style: _sub(dark)),
              const SizedBox(height: 8),
              Text(
                balance,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: sukoonGlassInk(dark),
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 14),
              _progressBar(0.68, dark: dark),
              const SizedBox(height: 8),
              Text(
                '٦٨٪ نقدي • ٣٢٪ أصول هادئة',
                style: TextStyle(
                  fontSize: 13,
                  color: sukoonGlassMutedInk(dark),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _actionRow(dark, const <(IconData, String)>[
          (Icons.arrow_upward_rounded, 'إرسال'),
          (Icons.arrow_downward_rounded, 'استلام'),
          (Icons.swap_horiz_rounded, 'تحويل'),
          (Icons.add_rounded, 'شحن'),
        ], onActionTap),
        const SizedBox(height: 22),
        _rowTile(
          dark: dark,
          icon: Icons.account_balance_wallet_rounded,
          title: 'نقدي',
          subtitle: 'متاح فورًا',
          trailing: '\$8,486',
          onTap: () => onAssetTap?.call('نقدي'),
        ),
        const SizedBox(height: 10),
        _rowTile(
          dark: dark,
          icon: Icons.eco_rounded,
          title: 'صندوق الهدوء',
          subtitle: 'عائد هادئ سنوي',
          trailing: '\$3,994',
          onTap: () => onAssetTap?.call('صندوق الهدوء'),
        ),
        const SizedBox(height: 10),
        _glassCard(
          dark: dark,
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.card_giftcard_rounded,
                color: SukoonGlassColors.goldSoft,
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'مكافآت سكون',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: sukoonGlassInk(dark),
                        height: 1.35,
                      ),
                    ),
                    Text(
                      'باقي خطوة واحدة لمستوى البذرة الذهبية',
                      style: TextStyle(
                        fontSize: 13,
                        color: sukoonGlassMutedInk(dark),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Health v2
// ---------------------------------------------------------------------------

/// Flagship health v2: rings, heart, sleep, water with live counters.
class SukoonHealthKitV17 extends StatefulWidget {
  const SukoonHealthKitV17({super.key, this.onMetricTap});

  final ValueChanged<String>? onMetricTap;

  @override
  State<SukoonHealthKitV17> createState() => _SukoonHealthKitV17State();
}

class _SukoonHealthKitV17State extends State<SukoonHealthKitV17> {
  int _water = 5;

  @override
  Widget build(BuildContext context) {
    const bool dark = false;
    return _KitScaffold(
      preset: SukoonCalmBackdropPresetV16.meadow,
      island: const _IslandPill(
        icon: Icons.favorite_rounded,
        text: 'نبضك هادئ • ٦٨',
      ),
      children: <Widget>[
        _eyebrow('الصحة'),
        const SizedBox(height: 8),
        Text('يومك متوازن', style: _title(dark)),
        const SizedBox(height: 20),
        _glassCard(
          dark: dark,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 92,
                height: 92,
                child: CustomPaint(
                  painter: _RingsPainterV17(
                    values: const <double>[0.82, 0.64, 0.45],
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'حلقات النشاط',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: sukoonGlassInk(dark),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('حركة ٨٢٪ • تمرين ٦٤٪ • وقوف ٤٥٪', style: _sub(dark)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _rowTile(
          dark: dark,
          icon: Icons.directions_walk_rounded,
          title: 'الخطوات',
          subtitle: 'هدف اليوم ١٠٬٠٠٠',
          trailing: '٧٬٤٢٠',
          onTap: () => widget.onMetricTap?.call('steps'),
        ),
        const SizedBox(height: 10),
        _rowTile(
          dark: dark,
          icon: Icons.bedtime_rounded,
          title: 'نوم الليلة الماضية',
          subtitle: 'عميق ١س ٤٠د • هادئ',
          trailing: '٧س ٢٥د',
          onTap: () => widget.onMetricTap?.call('sleep'),
        ),
        const SizedBox(height: 10),
        _glassCard(
          dark: dark,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.water_drop_rounded,
                color: SukoonGlassColors.sage,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'الماء',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: sukoonGlassInk(dark),
                        height: 1.35,
                      ),
                    ),
                    Text('$_water من ٨ أكواب', style: _sub(dark)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _water = (_water + 1).clamp(0, 8)),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: SukoonGlassColors.sage,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Color(0xFFF7F5EC),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RingsPainterV17 extends CustomPainter {
  _RingsPainterV17({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    const List<Color> colors = <Color>[
      SukoonGlassColors.sage,
      SukoonGlassColors.olive,
      SukoonGlassColors.gold,
    ];
    final Offset centre = size.center(Offset.zero);
    for (int i = 0; i < values.length; i++) {
      final double radius = size.shortestSide / 2 - 6 - i * 13;
      final Paint track = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = colors[i].withValues(alpha: 0.16);
      final Paint arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = colors[i];
      canvas.drawCircle(centre, radius, track);
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius),
        -1.5708,
        6.2832 * values[i].clamp(0.0, 1.0),
        false,
        arc,
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainterV17 old) => old.values != values;
}

// ---------------------------------------------------------------------------
// Sleep (new in v17)
// ---------------------------------------------------------------------------

/// Flagship sleep kit: wind-down ritual, island sleep timer state,
/// morning report. The calmest kit in the library.
class SukoonSleepKitV17 extends StatefulWidget {
  const SukoonSleepKitV17({super.key, this.onWindDownTap});

  final ValueChanged<String>? onWindDownTap;

  @override
  State<SukoonSleepKitV17> createState() => _SukoonSleepKitV17State();
}

class _SukoonSleepKitV17State extends State<SukoonSleepKitV17> {
  final Set<String> _done = <String>{'إضاءة خافتة'};

  static const List<(IconData, String, String)> _ritual =
      <(IconData, String, String)>[
        (
          Icons.lightbulb_outline_rounded,
          'إضاءة خافتة',
          'خفّت الأنوار قبل ساعة',
        ),
        (Icons.phone_disabled_rounded, 'هاتف بعيد', 'الجزيرة تتولى الإشعارات'),
        (Icons.menu_book_rounded, 'قراءة هادئة', 'عشر صفحات من كتابك'),
        (Icons.self_improvement_rounded, 'تنفّس سكون', 'أربع دورات بطيئة'),
      ];

  @override
  Widget build(BuildContext context) {
    const bool dark = true;
    return _KitScaffold(
      preset: SukoonCalmBackdropPresetV16.oliveNight,
      dark: dark,
      island: const _IslandPill(
        icon: Icons.nightlight_round,
        text: 'وضع النوم • المنبه ٦:٣٠ ص',
      ),
      children: <Widget>[
        _eyebrow('النوم'),
        const SizedBox(height: 8),
        Text('ليلة هادئة قادمة', style: _title(dark)),
        const SizedBox(height: 6),
        Text('هدفك ٧ ساعات ونصف، والجزيرة ستحرس هدوءك.', style: _sub(dark)),
        const SizedBox(height: 20),
        _glassCard(
          dark: dark,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.bedtime_rounded,
                size: 34,
                color: SukoonGlassColors.goldSoft,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'الاستيقاظ ٦:٣٠ صباحًا',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: sukoonGlassInk(dark),
                        height: 1.35,
                      ),
                    ),
                    Text('نوم عميق متوقع في أول الليل', style: _sub(dark)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'طقوس التهدئة',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: sukoonGlassInk(dark),
          ),
        ),
        const SizedBox(height: 12),
        for (final (IconData icon, String title, String sub)
            in _ritual) ...<Widget>[
          _glassCard(
            dark: dark,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () {
              setState(() {
                if (_done.contains(title)) {
                  _done.remove(title);
                } else {
                  _done.add(title);
                }
              });
              widget.onWindDownTap?.call(title);
            },
            child: Row(
              children: <Widget>[
                Icon(icon, size: 23, color: SukoonGlassColors.goldSoft),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: sukoonGlassInk(dark),
                          height: 1.35,
                        ),
                      ),
                      Text(sub, style: _sub(dark)),
                    ],
                  ),
                ),
                Icon(
                  _done.contains(title)
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: _done.contains(title)
                      ? SukoonGlassColors.sageSoft
                      : sukoonGlassMutedInk(dark),
                  size: 24,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        _glassCard(
          dark: dark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'تقرير الصباح',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: sukoonGlassInk(dark),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 8),
              _progressBar(0.88, dark: dark),
              const SizedBox(height: 8),
              Text('جودة نومك أمس ٨٨٪ • استيقاظ واحد قصير', style: _sub(dark)),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Learning v2
// ---------------------------------------------------------------------------

/// Flagship learning v2: streak, continue lesson, calm quiz card.
class SukoonLearningKitV17 extends StatefulWidget {
  const SukoonLearningKitV17({super.key, this.onLessonTap, this.onQuizAnswer});

  final ValueChanged<String>? onLessonTap;
  final ValueChanged<bool>? onQuizAnswer;

  @override
  State<SukoonLearningKitV17> createState() => _SukoonLearningKitV17State();
}

class _SukoonLearningKitV17State extends State<SukoonLearningKitV17> {
  int? _answer;

  @override
  Widget build(BuildContext context) {
    const bool dark = false;
    return _KitScaffold(
      preset: SukoonCalmBackdropPresetV16.meadow,
      island: const _IslandPill(
        icon: Icons.local_fire_department_rounded,
        text: 'سلسلة ١٢ يومًا من التعلم',
      ),
      children: <Widget>[
        _eyebrow('التعلّم'),
        const SizedBox(height: 8),
        Text('أكمل من حيث توقفت', style: _title(dark)),
        const SizedBox(height: 20),
        _glassCard(
          dark: dark,
          padding: const EdgeInsets.all(20),
          onTap: () => widget.onLessonTap?.call('الدرس الحالي'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'أساسيات التصميم الهادئ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: sukoonGlassInk(dark),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 6),
              Text('الدرس ٧ • الزجاج والضوء • ٩ دقائق', style: _sub(dark)),
              const SizedBox(height: 14),
              _progressBar(0.58),
              const SizedBox(height: 8),
              Text('أكملت ٥٨٪ من المسار', style: _sub(dark)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _rowTile(
          dark: dark,
          icon: Icons.palette_rounded,
          title: 'تناغم الألوان',
          subtitle: 'الدرس ٨ • غدًا',
          trailing: '١٢د',
          onTap: () => widget.onLessonTap?.call('تناغم الألوان'),
        ),
        const SizedBox(height: 10),
        _rowTile(
          dark: dark,
          icon: Icons.animation_rounded,
          title: 'حركة البذرة',
          subtitle: 'الدرس ٩ • بعد غد',
          trailing: '١٠د',
          onTap: () => widget.onLessonTap?.call('حركة البذرة'),
        ),
        const SizedBox(height: 22),
        _glassCard(
          dark: dark,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'سؤال سريع',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: sukoonGlassInk(dark),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 6),
              Text('ما سر الزجاج الهادئ في سكون؟', style: _sub(dark)),
              const SizedBox(height: 12),
              for (final (int i, String label) in <(int, String)>[
                (0, 'توهج قوي يلفت العين'),
                (1, 'ضبابية مطفية وحافة شعرية'),
              ]) ...<Widget>[
                GestureDetector(
                  onTap: () {
                    setState(() => _answer = i);
                    widget.onQuizAnswer?.call(i == 1);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _answer == i
                          ? SukoonGlassColors.sage.withValues(alpha: 0.16)
                          : sukoonGlassInk(dark).withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _answer == i
                            ? SukoonGlassColors.sage
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: sukoonGlassInk(dark),
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (_answer != null)
                Text(
                  _answer == 1
                      ? 'صحيح — الهدوء هو البصمة.'
                      : 'ليس تمامًا — سكون بلا توهج.',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: SukoonGlassColors.sage,
                    height: 1.35,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Social v2 (with audio-reactive island moment)
// ---------------------------------------------------------------------------

/// Flagship social v2: stories, a calm post, and a voice-note moment
/// where the island reacts to the audio level.
class SukoonSocialKitV17 extends StatefulWidget {
  const SukoonSocialKitV17({
    super.key,
    this.levelSource,
    this.onStoryTap,
    this.onLikeChanged,
  });

  /// Optional real level source for the voice-note island; a gentle
  /// simulation is used when omitted.
  final SukoonAudioLevelSource? levelSource;
  final ValueChanged<String>? onStoryTap;
  final ValueChanged<bool>? onLikeChanged;

  @override
  State<SukoonSocialKitV17> createState() => _SukoonSocialKitV17State();
}

class _SukoonSocialKitV17State extends State<SukoonSocialKitV17> {
  bool _liked = false;
  late final SukoonAudioLevelSource _source =
      widget.levelSource ?? SukoonSimulatedLevelSource();

  static const List<String> _stories = <String>[
    'ليلى',
    'عمر',
    'سارة',
    'يوسف',
    'نور',
  ];

  @override
  Widget build(BuildContext context) {
    const bool dark = false;
    return _KitScaffold(
      preset: SukoonCalmBackdropPresetV16.ivory,
      island: SukoonIslandAudio(
        source: _source,
        title: 'رسالة صوتية من ليلى',
        subtitle: '٠:٤٢ • تُشغَّل الآن',
        expanded: true,
      ),
      children: <Widget>[
        _eyebrow('اجتماعي'),
        const SizedBox(height: 8),
        Text('أصدقاؤك بهدوء', style: _title(dark)),
        const SizedBox(height: 20),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _stories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (BuildContext context, int i) {
              return GestureDetector(
                onTap: () => widget.onStoryTap?.call(_stories[i]),
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: SukoonGlassColors.gold,
                          width: 2.5,
                        ),
                        color: SukoonGlassColors.sage.withValues(alpha: 0.14),
                      ),
                      child: Center(
                        child: Text(
                          _stories[i].characters.first,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: SukoonGlassColors.sage,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _stories[i],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: sukoonGlassInk(dark),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _glassCard(
          dark: dark,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: SukoonGlassColors.olive.withValues(alpha: 0.18),
                    ),
                    child: const Center(
                      child: Text(
                        'ل',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: SukoonGlassColors.olive,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'ليلى حسن',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: sukoonGlassInk(dark),
                            height: 1.35,
                          ),
                        ),
                        Text('قبل ساعة • القاهرة', style: _sub(dark)),
                      ],
                    ),
                  ),
                  const SukoonGlassSeed(size: 7),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'صباح هادئ وتصميم يتنفس. أحيانًا أقلّ ضجيجًا يعني أكثر حضورًا.',
                style: TextStyle(
                  fontSize: 15.5,
                  color: sukoonGlassInk(dark),
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: () {
                      setState(() => _liked = !_liked);
                      widget.onLikeChanged?.call(_liked);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          _liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 21,
                          color: _liked
                              ? SukoonGlassColors.gold
                              : sukoonGlassMutedInk(dark),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _liked ? '١٢٩' : '١٢٨',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: sukoonGlassInk(dark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 22),
                  Icon(
                    Icons.mode_comment_outlined,
                    size: 20,
                    color: sukoonGlassMutedInk(dark),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '١٤',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: sukoonGlassInk(dark),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 20,
                    color: sukoonGlassMutedInk(dark),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// One-line app shells
// ---------------------------------------------------------------------------

/// One-line flagship apps (library-first: a whole calm screen in a line).
abstract final class SukoonFlagshipAppsV17 {
  static Widget banking() => const SukoonBankingKitV17();
  static Widget wallet() => const SukoonWalletKitV17();
  static Widget health() => const SukoonHealthKitV17();
  static Widget sleep() => const SukoonSleepKitV17();
  static Widget learning() => const SukoonLearningKitV17();
  static Widget social() => const SukoonSocialKitV17();
}
