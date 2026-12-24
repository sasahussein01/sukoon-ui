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
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../text_field.dart';
import '../app/sukoon_app.dart';
import '../feedback/sukoon_feedback.dart';
import '../layout/sukoon_layout.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Life kits: banking (balance card, transactions, transfer sheet),
/// smart home (device tiles, thermostat dial) and weather (header,
/// hourly strip, temperature curve).
///
/// Deep sage-teal gradients with golden seed highlights, petal corners
/// and glass chips; colors derive from the active theme and Arabic
/// strings are overridable defaults. No network images anywhere —
/// gradients, icons and [ImageProvider] parameters only.

// ---------------------------------------------------------------------------
// Banking
// ---------------------------------------------------------------------------

/// Gradient balance card with a hide/show eye toggle and a frosted
/// masked-card-number chip.
class SukoonBalanceCard extends StatefulWidget {
  const SukoonBalanceCard({
    super.key,
    required this.balanceLabel,
    this.label = 'الرصيد المتاح',
    this.holderName,
    this.maskedCardNumber,
    this.initiallyHidden = false,
    this.onVisibilityChanged,
    this.onTap,
    this.gradientColors,
    this.showLabel = 'إظهار الرصيد',
    this.hideLabel = 'إخفاء الرصيد',
    this.hiddenLabel = 'الرصيد مخفي',
  });

  /// Formatted balance, e.g. `١٢٬٤٥٠٫٠٠ ج.م` — formatting is yours.
  final String balanceLabel;

  /// Caption above the balance.
  final String label;

  /// Card holder name (bottom-start).
  final String? holderName;

  /// Masked card number, e.g. `•••• •••• •••• ٤٨٢١`.
  final String? maskedCardNumber;

  /// Start with the balance hidden.
  final bool initiallyHidden;

  /// Called when the eye toggle flips visibility.
  final ValueChanged<bool>? onVisibilityChanged;

  /// Card tap handler.
  final VoidCallback? onTap;

  /// Gradient override; deep sage-teal → gold by default.
  final List<Color>? gradientColors;

  /// Semantics label for the eye while hidden.
  final String showLabel;

  /// Semantics label for the eye while visible.
  final String hideLabel;

  /// Semantics label announced instead of the balance while hidden.
  final String hiddenLabel;

  @override
  State<SukoonBalanceCard> createState() => _SukoonBalanceCardState();
}

class _SukoonBalanceCardState extends State<SukoonBalanceCard> {
  late bool _hidden = widget.initiallyHidden;

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() => _hidden = !_hidden);
    widget.onVisibilityChanged?.call(!_hidden);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final List<Color> gradient =
        widget.gradientColors ??
        <Color>[
          Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.88),
            const Color(0xFF0D1411),
          ),
          scheme.primary,
          Color.alphaBlend(
            scheme.tertiary.withValues(alpha: 0.65),
            scheme.primary,
          ),
        ];
    final Widget card = Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: gradient,
        ),
        shape: const SukoonPetalBorder(
          radius: SukoonRadius.xl,
          seedRadius: SukoonRadius.sm,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          // Decorative seed rings drifting off the top-end corner.
          PositionedDirectional(
            top: -52,
            end: -36,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                  width: 22,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -30,
            start: -18,
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.tertiary.withValues(alpha: 0.22),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.label,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _hidden ? widget.showLabel : widget.hideLabel,
                    onPressed: _toggle,
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Semantics(
                label: _hidden ? widget.hiddenLabel : widget.balanceLabel,
                child: ExcludeSemantics(
                  child: AnimatedSwitcher(
                    duration: reduce ? Duration.zero : SukoonMotion.bloom,
                    switchInCurve: SukoonMotion.bloomCurve,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.18),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                    child: Align(
                      key: ValueKey<bool>(_hidden),
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        _hidden ? '••••••' : widget.balanceLabel,
                        style: context.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: _hidden ? 3 : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.holderName != null ||
                  widget.maskedCardNumber != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                Row(
                  children: <Widget>[
                    if (widget.holderName != null)
                      Expanded(
                        child: Text(
                          widget.holderName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (widget.maskedCardNumber != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SukoonSpacing.sm,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          // Frosted glass chip over the gradient.
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(
                            SukoonRadius.pill,
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          widget.maskedCardNumber!,
                          textDirection: TextDirection.ltr,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
    if (widget.onTap == null) return card;
    return SukoonPressable(onTap: widget.onTap, child: card);
  }
}

/// One bank transaction row: petal icon medallion, title, date and a
/// signed amount (income in sage-teal, expense calm ink / error tint).
class SukoonTransactionTile extends StatelessWidget {
  const SukoonTransactionTile({
    super.key,
    required this.title,
    required this.amountLabel,
    this.subtitle,
    this.icon = Icons.swap_horiz_rounded,
    this.isIncome = false,
    this.onTap,
  });

  /// Transaction title, e.g. `تحويل من أحمد`.
  final String title;

  /// Formatted signed amount, e.g. `+٥٠٠ ج.م` or `−١٢٠ ج.م`.
  final String amountLabel;

  /// Date / category line.
  final String? subtitle;

  /// Medallion icon.
  final IconData icon;

  /// True colors the amount and medallion as income.
  final bool isIncome;

  /// Tap handler.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget tile = Padding(
      padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
      child: Row(
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: ShapeDecoration(
              color: isIncome
                  ? scheme.primaryContainer
                  : scheme.surfaceContainer,
              shape: const SukoonPetalBorder(radius: 19, seedRadius: 8),
            ),
            child: Icon(
              icon,
              size: 24,
              color: isIncome
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                size: 15,
                color: isIncome ? scheme.primary : scheme.error,
              ),
              const SizedBox(width: 3),
              Text(
                amountLabel,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isIncome ? scheme.primary : scheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      label: '$title${subtitle == null ? '' : '، $subtitle'}، $amountLabel',
      child: onTap == null ? tile : SukoonPressable(onTap: onTap, child: tile),
    );
  }
}

/// A person money can be sent to in [SukoonTransferSheet].
class SukoonTransferRecipient {
  const SukoonTransferRecipient({
    required this.id,
    required this.name,
    this.avatarImage,
    this.subtitle,
  });

  /// Stable identifier handed back through the callback.
  final String id;

  /// Display name.
  final String name;

  /// Optional avatar photo (initials petal when null).
  final ImageProvider? avatarImage;

  /// Bank / account hint under the name.
  final String? subtitle;
}

/// Quick-transfer sheet content: recipient picker, amount field with
/// quick-amount chips, optional note and a transfer CTA.
///
/// Present it with [showSukoonTransferSheet] or embed it anywhere.
class SukoonTransferSheet extends StatefulWidget {
  const SukoonTransferSheet({
    super.key,
    this.recipients = const <SukoonTransferRecipient>[],
    this.onTransfer,
    this.title = 'تحويل سريع',
    this.amountHint = 'المبلغ',
    this.currencyLabel = 'ج.م',
    this.quickAmounts = const <String>['١٠٠', '٥٠٠', '١٠٠٠'],
    this.showNote = true,
    this.noteHint = 'ملاحظة (اختياري)',
    this.ctaLabel = 'حوّل الآن',
    this.recipientsLabel = 'إلى',
  });

  /// People to choose from (section hidden when empty).
  final List<SukoonTransferRecipient> recipients;

  /// Called with the chosen recipient (null when none), the raw amount
  /// text and the note when the CTA is tapped.
  final void Function(
    SukoonTransferRecipient? recipient,
    String amount,
    String note,
  )?
  onTransfer;

  /// Sheet headline.
  final String title;

  /// Amount field placeholder.
  final String amountHint;

  /// Currency suffix inside the amount field.
  final String currencyLabel;

  /// Quick-amount chips that fill the amount field.
  final List<String> quickAmounts;

  /// Show the optional note field.
  final bool showNote;

  /// Note field placeholder.
  final String noteHint;

  /// Transfer button label.
  final String ctaLabel;

  /// Caption above the recipient row.
  final String recipientsLabel;

  @override
  State<SukoonTransferSheet> createState() => _SukoonTransferSheetState();
}

class _SukoonTransferSheetState extends State<SukoonTransferSheet> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  SukoonTransferRecipient? _recipient;

  @override
  void initState() {
    super.initState();
    _amount.addListener(_refresh);
  }

  @override
  void dispose() {
    _amount.removeListener(_refresh);
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool get _canTransfer =>
      _amount.text.trim().isNotEmpty &&
      (widget.recipients.isEmpty || _recipient != null);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    InputDecoration fieldDecoration(String hint, {String? suffix}) {
      return InputDecoration(
        hintText: hint,
        suffixText: suffix,
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const SukoonSeedDot(size: 10),
            const SizedBox(width: SukoonSpacing.xs),
            Text(
              widget.title,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        if (widget.recipients.isNotEmpty) ...<Widget>[
          const SizedBox(height: SukoonSpacing.md),
          Text(
            widget.recipientsLabel,
            style: context.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.recipients.length,
              separatorBuilder: (BuildContext context, int i) =>
                  const SizedBox(width: SukoonSpacing.sm),
              itemBuilder: (BuildContext context, int i) {
                final SukoonTransferRecipient person = widget.recipients[i];
                final bool selected = person.id == _recipient?.id;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: person.name,
                  child: SukoonPressable(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _recipient = person);
                    },
                    haptics: false,
                    child: AnimatedContainer(
                      duration: reduce ? Duration.zero : SukoonMotion.bloom,
                      curve: SukoonMotion.bloomCurve,
                      width: 84,
                      padding: const EdgeInsets.symmetric(
                        vertical: SukoonSpacing.sm,
                        horizontal: 6,
                      ),
                      decoration: ShapeDecoration(
                        color: selected
                            ? scheme.primaryContainer.withValues(alpha: 0.6)
                            : scheme.surfaceContainerLow,
                        shape: SukoonPetalBorder(
                          radius: SukoonRadius.md,
                          seedRadius: 8,
                          side: BorderSide(
                            color: selected
                                ? scheme.tertiary
                                : scheme.outlineVariant,
                            width: selected ? 2 : 1,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SukoonAvatar(
                            name: person.name,
                            image: person.avatarImage,
                            size: 44,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (person.subtitle != null)
                            Text(
                              person.subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: SukoonSpacing.md),
        TextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          decoration: fieldDecoration(
            widget.amountHint,
            suffix: widget.currencyLabel,
          ),
        ),
        if (widget.quickAmounts.isNotEmpty) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final String amount in widget.quickAmounts)
                Semantics(
                  button: true,
                  label: '$amount ${widget.currencyLabel}',
                  child: SukoonPressable(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _amount.text = amount;
                      _amount.selection = TextSelection.collapsed(
                        offset: amount.length,
                      );
                    },
                    haptics: false,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.md,
                        vertical: SukoonSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Text(
                        amount,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: scheme.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (widget.showNote) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          TextField(
            controller: _note,
            decoration: fieldDecoration(widget.noteHint),
          ),
        ],
        const SizedBox(height: SukoonSpacing.lg),
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: _canTransfer && widget.onTransfer != null
                ? () => widget.onTransfer!(
                    _recipient,
                    _amount.text.trim(),
                    _note.text.trim(),
                  )
                : null,
            icon: const Icon(Icons.send_rounded, size: 20),
            label: Text(widget.ctaLabel),
          ),
        ),
      ],
    );
  }
}

/// Shows [SukoonTransferSheet] in a Sukoon modal bottom sheet.
Future<void> showSukoonTransferSheet(
  BuildContext context, {
  List<SukoonTransferRecipient> recipients = const <SukoonTransferRecipient>[],
  void Function(SukoonTransferRecipient? recipient, String amount, String note)?
  onTransfer,
  String title = 'تحويل سريع',
  String currencyLabel = 'ج.م',
  String ctaLabel = 'حوّل الآن',
}) {
  return SukoonSheets.show<void>(
    context,
    builder: (BuildContext context) => SukoonTransferSheet(
      recipients: recipients,
      onTransfer: onTransfer,
      title: title,
      currencyLabel: currencyLabel,
      ctaLabel: ctaLabel,
    ),
  );
}

// ---------------------------------------------------------------------------
// Smart home
// ---------------------------------------------------------------------------

/// Smart-device tile: glassy gradient when on, quiet stone when off,
/// with icon, room, live value and a seed toggle pill.
class SukoonDeviceTile extends StatelessWidget {
  const SukoonDeviceTile({
    super.key,
    required this.name,
    required this.icon,
    required this.isOn,
    this.valueLabel,
    this.roomLabel,
    this.onChanged,
    this.onLabel = 'يعمل',
    this.offLabel = 'متوقف',
  });

  /// Device name, e.g. `إضاءة الصالة`.
  final String name;

  /// Device icon.
  final IconData icon;

  /// Power state.
  final bool isOn;

  /// Live value, e.g. `٨٠٪` or `٢٢°`.
  final String? valueLabel;

  /// Room / location line.
  final String? roomLabel;

  /// Called with the new power state on tap (tile inert when null).
  final ValueChanged<bool>? onChanged;

  /// State caption while on.
  final String onLabel;

  /// State caption while off.
  final String offLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: onChanged != null,
      toggled: isOn,
      label:
          '$name${roomLabel == null ? '' : '، $roomLabel'}، '
          '${isOn ? onLabel : offLabel}'
          '${valueLabel == null ? '' : '، $valueLabel'}',
      child: SukoonPressable(
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged!(!isOn);
              },
        haptics: false,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          padding: const EdgeInsets.all(SukoonSpacing.md),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: isOn
                  ? <Color>[
                      scheme.primaryContainer,
                      scheme.tertiaryContainer.withValues(alpha: 0.85),
                    ]
                  : <Color>[
                      scheme.surfaceContainerLow,
                      scheme.surfaceContainerLow,
                    ],
            ),
            shape: SukoonPetalBorder(
              radius: SukoonRadius.lg,
              seedRadius: SukoonRadius.xs,
              side: BorderSide(
                color: isOn
                    ? scheme.primary.withValues(alpha: 0.35)
                    : scheme.outlineVariant,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: ShapeDecoration(
                      color: isOn
                          ? scheme.surface.withValues(alpha: 0.65)
                          : scheme.surfaceContainer,
                      shape: const SukoonPetalBorder(radius: 19, seedRadius: 8),
                    ),
                    child: Icon(
                      icon,
                      size: 25,
                      color: isOn
                          ? scheme.primary
                          : scheme.onSurfaceVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  const Spacer(),
                  // Seed toggle pill.
                  AnimatedContainer(
                    duration: reduce ? Duration.zero : SukoonMotion.bloom,
                    curve: SukoonMotion.bloomCurve,
                    width: 46,
                    height: 27,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isOn ? scheme.primary : scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      border: Border.all(
                        color: isOn ? scheme.primary : scheme.outlineVariant,
                      ),
                    ),
                    alignment: isOn
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: Container(
                      width: 19,
                      height: 19,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isOn ? scheme.tertiary : scheme.outline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SukoonSpacing.sm),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                roomLabel ?? (isOn ? onLabel : offLabel),
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (valueLabel != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  valueLabel!,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isOn ? scheme.primary : scheme.onSurfaceVariant,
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

/// Circular thermostat dial: drag around the petal arc (or tap a point
/// on it) to set the temperature; ticks, golden thumb and a big center
/// readout. Exposed to accessibility as a slider.
class SukoonThermostatDial extends StatelessWidget {
  const SukoonThermostatDial({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 16,
    this.max = 30,
    this.unitLabel = '°',
    this.label = 'درجة الحرارة',
    this.modeLabel,
    this.size = 260,
    this.decimals = 0,
  }) : assert(max > min, 'max must exceed min');

  /// Current temperature.
  final double value;

  /// Called continuously while dragging (clamped to [min]..[max]).
  final ValueChanged<double> onChanged;

  /// Minimum temperature.
  final double min;

  /// Maximum temperature.
  final double max;

  /// Unit suffix, e.g. `°` or `°C`.
  final String unitLabel;

  /// Caption under the readout.
  final String label;

  /// Optional mode chip, e.g. `تبريد` / `تدفئة`.
  final String? modeLabel;

  /// Dial diameter.
  final double size;

  /// Decimal places in the readout.
  final int decimals;

  // Arc geometry: starts at bottom-left (135°) and sweeps 270° clockwise,
  // leaving a calm gap at the bottom. Physical (LTR) in every locale.
  static const double _startDeg = 135;
  static const double _sweepDeg = 270;

  double get _fraction => ((value - min) / (max - min)).clamp(0.0, 1.0);

  void _handlePosition(Offset position) {
    final Offset center = Offset(size / 2, size / 2);
    final Offset delta = position - center;
    if (delta.distance < size * 0.12) return; // ignore center taps
    double deg = math.atan2(delta.dy, delta.dx) * 180 / math.pi;
    if (deg < 0) deg += 360;
    double swept = deg - _startDeg;
    if (swept < 0) swept += 360;
    final double fraction;
    if (swept <= _sweepDeg) {
      fraction = swept / _sweepDeg;
    } else {
      // In the bottom gap: snap to the nearer end.
      fraction = swept - _sweepDeg < (360 - _sweepDeg) / 2 ? 1 : 0;
    }
    final double next = min + fraction * (max - min);
    if ((next.round() != value.round()) && decimals == 0) {
      HapticFeedback.selectionClick();
    }
    onChanged(next.clamp(min, max));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final String readout = '${value.toStringAsFixed(decimals)}$unitLabel';
    return Semantics(
      slider: true,
      label: label,
      value: readout,
      increasedValue:
          '${(value + 1).clamp(min, max).toStringAsFixed(decimals)}$unitLabel',
      decreasedValue:
          '${(value - 1).clamp(min, max).toStringAsFixed(decimals)}$unitLabel',
      onIncrease: () => onChanged((value + 1).clamp(min, max)),
      onDecrease: () => onChanged((value - 1).clamp(min, max)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (TapDownDetails d) => _handlePosition(d.localPosition),
        onPanUpdate: (DragUpdateDetails d) => _handlePosition(d.localPosition),
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                size: Size.square(size),
                painter: _ThermostatPainter(
                  fraction: _fraction,
                  trackColor: scheme.outlineVariant,
                  arcColor: scheme.primary,
                  thumbColor: scheme.tertiary,
                  tickColor: scheme.outline.withValues(alpha: 0.7),
                  tickCount: (max - min).round() + 1,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    readout,
                    style: context.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    label,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (modeLabel != null) ...<Widget>[
                    const SizedBox(height: SukoonSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.sm,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                      child: Text(
                        modeLabel!,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Positioned(
                bottom: size * 0.045,
                left: size * 0.16,
                child: Text(
                  '${min.toStringAsFixed(0)}$unitLabel',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Positioned(
                bottom: size * 0.045,
                right: size * 0.16,
                child: Text(
                  '${max.toStringAsFixed(0)}$unitLabel',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThermostatPainter extends CustomPainter {
  const _ThermostatPainter({
    required this.fraction,
    required this.trackColor,
    required this.arcColor,
    required this.thumbColor,
    required this.tickColor,
    required this.tickCount,
  });

  final double fraction;
  final Color trackColor;
  final Color arcColor;
  final Color thumbColor;
  final Color tickColor;
  final int tickCount;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 26;
    const double start = SukoonThermostatDial._startDeg * math.pi / 180;
    const double sweep = SukoonThermostatDial._sweepDeg * math.pi / 180;
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    // Ticks just inside the arc.
    final Paint tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < tickCount; i++) {
      final double angle = start + sweep * (i / (tickCount - 1));
      final Offset outer =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 16);
      final Offset inner =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 24);
      canvas.drawLine(inner, outer, tickPaint);
    }

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, start, sweep, false, trackPaint);

    if (fraction > 0) {
      final Paint arcPaint = Paint()
        ..color = arcColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(arcRect, start, sweep * fraction, false, arcPaint);
    }

    // Golden seed thumb.
    final double thumbAngle = start + sweep * fraction;
    final Offset thumb =
        center + Offset(math.cos(thumbAngle), math.sin(thumbAngle)) * radius;
    canvas.drawCircle(thumb, 13, Paint()..color = thumbColor);
    canvas.drawCircle(
      thumb,
      13,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(thumb, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ThermostatPainter oldDelegate) {
    return fraction != oldDelegate.fraction ||
        trackColor != oldDelegate.trackColor ||
        arcColor != oldDelegate.arcColor ||
        thumbColor != oldDelegate.thumbColor ||
        tickCount != oldDelegate.tickCount;
  }
}

// ---------------------------------------------------------------------------
// Weather
// ---------------------------------------------------------------------------

/// Gradient weather hero: city, huge temperature, condition and a
/// frosted icon medallion.
class SukoonWeatherHeader extends StatelessWidget {
  const SukoonWeatherHeader({
    super.key,
    required this.temperatureLabel,
    required this.conditionLabel,
    this.cityLabel,
    this.highLowLabel,
    this.icon = Icons.wb_sunny_rounded,
    this.gradientColors,
    this.onTap,
  });

  /// Formatted temperature, e.g. `٢٤°`.
  final String temperatureLabel;

  /// Condition text, e.g. `مشمس وصافٍ`.
  final String conditionLabel;

  /// City name with a location pin.
  final String? cityLabel;

  /// High / low line, e.g. `العظمى ٢٨° · الصغرى ١٩°`.
  final String? highLowLabel;

  /// Condition icon in the frosted medallion.
  final IconData icon;

  /// Gradient override; sage-teal sky → golden horizon by default.
  final List<Color>? gradientColors;

  /// Tap handler.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> gradient =
        gradientColors ??
        <Color>[
          scheme.primary,
          Color.alphaBlend(
            scheme.tertiary.withValues(alpha: 0.55),
            scheme.primary,
          ),
        ];
    final Widget header = Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: gradient,
        ),
        shape: const SukoonPetalBorder(
          radius: SukoonRadius.xl,
          seedRadius: SukoonRadius.sm,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -44,
            end: -28,
            child: Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (cityLabel != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.location_on_rounded,
                            size: 17,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              cityLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    Text(
                      temperatureLabel,
                      style: context.textTheme.displayLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                    Text(
                      conditionLabel,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (highLowLabel != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        highLowLabel!,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 84,
                height: 84,
                decoration: ShapeDecoration(
                  // Frosted glass medallion over the sky gradient.
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: SukoonPetalBorder(
                    radius: 30,
                    seedRadius: 11,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.32),
                    ),
                  ),
                ),
                child: Icon(icon, size: 44, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      label:
          '${cityLabel ?? ''} $temperatureLabel، $conditionLabel'
          '${highLowLabel == null ? '' : '، $highLowLabel'}',
      child: onTap == null
          ? header
          : SukoonPressable(onTap: onTap, child: header),
    );
  }
}

/// One hour in [SukoonHourlyStrip].
class SukoonHourForecast {
  const SukoonHourForecast({
    required this.timeLabel,
    required this.temperatureLabel,
    this.icon = Icons.wb_sunny_rounded,
    this.precipitationLabel,
  });

  /// Hour label, e.g. `الآن` or `٣ م`.
  final String timeLabel;

  /// Formatted temperature, e.g. `٢٤°`.
  final String temperatureLabel;

  /// Condition icon.
  final IconData icon;

  /// Rain chance, e.g. `٢٠٪` (hidden when null).
  final String? precipitationLabel;
}

/// Horizontally scrolling hourly forecast strip with petal hour cards.
class SukoonHourlyStrip extends StatelessWidget {
  const SukoonHourlyStrip({
    super.key,
    required this.hours,
    this.selectedIndex = 0,
    this.onHourSelected,
    this.height = 126,
  });

  /// Hours in chronological order (reading direction).
  final List<SukoonHourForecast> hours;

  /// Highlighted hour (usually "now").
  final int selectedIndex;

  /// Called when an hour card is tapped.
  final ValueChanged<int>? onHourSelected;

  /// Strip height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hours.length,
        separatorBuilder: (BuildContext context, int i) =>
            const SizedBox(width: SukoonSpacing.xs),
        itemBuilder: (BuildContext context, int i) {
          final SukoonHourForecast hour = hours[i];
          final bool selected = i == selectedIndex;
          return Semantics(
            button: onHourSelected != null,
            selected: selected,
            label:
                '${hour.timeLabel}، ${hour.temperatureLabel}'
                '${hour.precipitationLabel == null ? '' : '، مطر ${hour.precipitationLabel}'}',
            child: SukoonPressable(
              onTap: onHourSelected == null ? null : () => onHourSelected!(i),
              child: AnimatedContainer(
                duration: reduce ? Duration.zero : SukoonMotion.bloom,
                curve: SukoonMotion.bloomCurve,
                width: 66,
                padding: const EdgeInsets.symmetric(
                  vertical: SukoonSpacing.sm,
                  horizontal: 4,
                ),
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: selected
                        ? <Color>[
                            scheme.primaryContainer,
                            scheme.tertiaryContainer.withValues(alpha: 0.85),
                          ]
                        : <Color>[
                            scheme.surfaceContainerLow,
                            scheme.surfaceContainerLow,
                          ],
                  ),
                  shape: SukoonPetalBorder(
                    radius: SukoonRadius.md,
                    seedRadius: 8,
                    side: BorderSide(
                      color: selected
                          ? scheme.primary.withValues(alpha: 0.4)
                          : scheme.outlineVariant,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      hour.timeLabel,
                      maxLines: 1,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Icon(
                      hour.icon,
                      size: 25,
                      color: selected ? scheme.tertiary : scheme.primary,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      hour.temperatureLabel,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (hour.precipitationLabel != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.water_drop_rounded,
                            size: 11,
                            color: scheme.primary.withValues(alpha: 0.75),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            hour.precipitationLabel!,
                            style: context.textTheme.labelSmall?.copyWith(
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
        },
      ),
    );
  }
}

/// Smooth temperature curve with golden seed dots, value labels and a
/// soft gradient fill — a calm Catmull-Rom spline, never jagged.
class SukoonTempCurve extends StatelessWidget {
  const SukoonTempCurve({
    super.key,
    required this.temperatures,
    this.labels,
    this.unitLabel = '°',
    this.height = 150,
    this.lineColor,
    this.semanticsLabel,
  });

  /// Temperature values in chronological order.
  final List<double> temperatures;

  /// Optional x-axis labels (times / days), same order as values.
  final List<String>? labels;

  /// Unit suffix for value labels.
  final String unitLabel;

  /// Chart height including labels.
  final double height;

  /// Curve color (theme primary by default).
  final Color? lineColor;

  /// Accessibility summary; a min–max range is announced by default.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    if (temperatures.isEmpty) return SizedBox(height: height);
    final ColorScheme scheme = context.colors;
    final double minTemp = temperatures.reduce(math.min);
    final double maxTemp = temperatures.reduce(math.max);
    return Semantics(
      label:
          semanticsLabel ??
          'درجات الحرارة من ${minTemp.round()}$unitLabel '
              'إلى ${maxTemp.round()}$unitLabel',
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size(double.infinity, height),
          painter: _TempCurvePainter(
            temperatures: temperatures,
            labels: labels,
            unitLabel: unitLabel,
            lineColor: lineColor ?? scheme.primary,
            dotColor: scheme.tertiary,
            fillColor: (lineColor ?? scheme.primary).withValues(alpha: 0.14),
            valueStyle:
                context.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ) ??
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            axisStyle:
                context.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ) ??
                const TextStyle(fontSize: 11),
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _TempCurvePainter extends CustomPainter {
  const _TempCurvePainter({
    required this.temperatures,
    required this.labels,
    required this.unitLabel,
    required this.lineColor,
    required this.dotColor,
    required this.fillColor,
    required this.valueStyle,
    required this.axisStyle,
    required this.textDirection,
  });

  final List<double> temperatures;
  final List<String>? labels;
  final String unitLabel;
  final Color lineColor;
  final Color dotColor;
  final Color fillColor;
  final TextStyle valueStyle;
  final TextStyle axisStyle;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final int count = temperatures.length;
    final double minTemp = temperatures.reduce(math.min);
    final double maxTemp = temperatures.reduce(math.max);
    final double range = math.max(1, maxTemp - minTemp);
    const double padX = 22;
    const double topPad = 26; // room for value labels
    final double bottomPad = labels == null ? 14 : 30;
    final double chartHeight = size.height - topPad - bottomPad;
    final double stepX = count == 1 ? 0 : (size.width - padX * 2) / (count - 1);

    Offset pointAt(int i) {
      final double x = count == 1 ? size.width / 2 : padX + stepX * i;
      final double t = (temperatures[i] - minTemp) / range;
      final double y = topPad + chartHeight * (1 - t);
      return Offset(x, y);
    }

    final List<Offset> points = <Offset>[
      for (int i = 0; i < count; i++) pointAt(i),
    ];

    // Smooth Catmull-Rom spline through the points.
    final Path line = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < count - 1; i++) {
      final Offset p0 = points[math.max(0, i - 1)];
      final Offset p1 = points[i];
      final Offset p2 = points[i + 1];
      final Offset p3 = points[math.min(count - 1, i + 2)];
      final Offset c1 = p1 + (p2 - p0) / 6;
      final Offset c2 = p2 - (p3 - p1) / 6;
      line.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }

    if (count > 1) {
      final Path fill = Path.from(line)
        ..lineTo(points.last.dx, size.height - bottomPad + 6)
        ..lineTo(points.first.dx, size.height - bottomPad + 6)
        ..close();
      canvas.drawPath(fill, Paint()..color = fillColor);
      canvas.drawPath(
        line,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (int i = 0; i < count; i++) {
      final Offset point = points[i];
      canvas.drawCircle(point, 5.5, Paint()..color = dotColor);
      canvas.drawCircle(
        point,
        5.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _drawLabel(
        canvas,
        '${temperatures[i].round()}$unitLabel',
        valueStyle,
        Offset(point.dx, point.dy - 12),
        above: true,
      );
      if (labels != null && i < labels!.length) {
        _drawLabel(
          canvas,
          labels![i],
          axisStyle,
          Offset(point.dx, size.height - bottomPad + 10),
          above: false,
        );
      }
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    TextStyle style,
    Offset anchor, {
    required bool above,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        anchor.dx - painter.width / 2,
        above ? anchor.dy - painter.height : anchor.dy,
      ),
    );
  }

  @override
  bool shouldRepaint(_TempCurvePainter oldDelegate) {
    return temperatures != oldDelegate.temperatures ||
        labels != oldDelegate.labels ||
        lineColor != oldDelegate.lineColor ||
        dotColor != oldDelegate.dotColor ||
        textDirection != oldDelegate.textDirection;
  }
}
