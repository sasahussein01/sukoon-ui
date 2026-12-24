// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 auth security: biometric prompt sheet with an animated
// fingerprint ring, PIN pad v2 (dots, shake-on-error, biometric key),
// session devices list with revoke, and two-factor setup with a painted
// QR-like code plus code entry. Host performs the real crypto/auth.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../../icons.dart';
import '../../../ink_well.dart';
import '../../../material.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import 'sukoon_auth_screens.dart' show SukoonAuthPrimaryButton;

/// حالة البصمة — biometric prompt state.
enum SukoonBiometricState {
  /// بانتظار البصمة — waiting for the finger/face.
  waiting,

  /// جارٍ التحقق — verifying.
  verifying,

  /// نجاح — success.
  success,

  /// فشل — failure (retry offered).
  failure,
}

/// ورقة طلب البصمة بحلقة بصمة متحركة وحالات نجاح/فشل.
///
/// Biometric prompt sheet: pulsing fingerprint ring, Arabic status text,
/// success bloom / failure shake states, and a PIN fallback action.
/// Present it in any sheet/dialog; drive [state] from the platform auth.
class SukoonBiometricSheet extends StatefulWidget {
  const SukoonBiometricSheet({
    super.key,
    this.state = SukoonBiometricState.waiting,
    this.title = 'تأكيد الهوية',
    this.message = 'ضع إصبعك على مستشعر البصمة للمتابعة',
    this.onUsePin,
    this.onCancel,
    this.onRetry,
  });

  final SukoonBiometricState state;
  final String title;
  final String message;

  /// استخدام الرقم السري بدلًا — use PIN instead.
  final VoidCallback? onUsePin;

  /// إلغاء — cancel.
  final VoidCallback? onCancel;

  /// إعادة المحاولة بعد فشل — retry after failure.
  final VoidCallback? onRetry;

  /// عرض الورقة كحوار سفلي — show as a bottom sheet dialog.
  static Future<void> show(
    BuildContext context, {
    required SukoonBiometricState state,
    VoidCallback? onUsePin,
    VoidCallback? onCancel,
    VoidCallback? onRetry,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierLabel: 'إغلاق',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      pageBuilder: (BuildContext context, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: context.colors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SukoonBiometricSheet(
            state: state,
            onUsePin: onUsePin,
            onCancel: onCancel,
            onRetry: onRetry,
          ),
        ),
      ),
    );
  }

  @override
  State<SukoonBiometricSheet> createState() => _SukoonBiometricSheetState();
}

class _SukoonBiometricSheetState extends State<SukoonBiometricSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String get _status => switch (widget.state) {
    SukoonBiometricState.waiting => widget.message,
    SukoonBiometricState.verifying => 'جارٍ التحقق…',
    SukoonBiometricState.success => 'تم التأكيد، أهلًا بك',
    SukoonBiometricState.failure => 'لم نتعرّف على البصمة، حاول مرة أخرى',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final Color ringColor = switch (widget.state) {
      SukoonBiometricState.success => colors.primary,
      SukoonBiometricState.failure => colors.error,
      _ => colors.secondary,
    };
    return Semantics(
      container: true,
      label: '${widget.title}. $_status',
      child: Padding(
        padding: const EdgeInsets.all(SukoonSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: SukoonSpacing.lg),
            Text(widget.title, style: context.textTheme.titleLarge),
            const SizedBox(height: SukoonSpacing.xl),
            AnimatedBuilder(
              animation: _pulse,
              builder: (BuildContext context, _) {
                final double t = reduce ? 0.5 : _pulse.value;
                return CustomPaint(
                  size: const Size(132, 132),
                  painter: _FingerprintRingPainter(
                    progress: t,
                    color: ringColor,
                    state: widget.state,
                  ),
                  child: SizedBox(
                    width: 132,
                    height: 132,
                    child: Icon(
                      switch (widget.state) {
                        SukoonBiometricState.success => Icons.check,
                        SukoonBiometricState.failure => Icons.close,
                        _ => Icons.fingerprint,
                      },
                      size: 56,
                      color: ringColor,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: SukoonSpacing.lg),
            Text(
              _status,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: SukoonSpacing.xl),
            if (widget.state == SukoonBiometricState.failure &&
                widget.onRetry != null)
              SukoonAuthPrimaryButton(
                label: 'إعادة المحاولة',
                onTap: widget.onRetry,
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (widget.onUsePin != null)
                  _textAction(context, 'استخدام الرقم السري', widget.onUsePin!),
                if (widget.onCancel != null)
                  _textAction(context, 'إلغاء', widget.onCancel!),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _textAction(BuildContext context, String label, VoidCallback onTap) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.md,
              vertical: SukoonSpacing.sm,
            ),
            child: Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FingerprintRingPainter extends CustomPainter {
  const _FingerprintRingPainter({
    required this.progress,
    required this.color,
    required this.state,
  });

  final double progress;
  final Color color;
  final SukoonBiometricState state;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double maxR = size.shortestSide / 2;
    // Concentric fingerprint arcs that breathe outward.
    for (int i = 0; i < 4; i++) {
      final double phase = (progress + i / 4) % 1.0;
      final double r = maxR * (0.45 + phase * 0.55);
      final double alpha =
          state == SukoonBiometricState.waiting ||
              state == SukoonBiometricState.verifying
          ? (1 - phase) * 0.55
          : 0.25;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = color.withValues(alpha: alpha),
      );
    }
    // Seed dot at the top of the ring.
    canvas.drawCircle(
      Offset(center.dx, center.dy - maxR * 0.92),
      4,
      Paint()..color = color,
    );
    if (state == SukoonBiometricState.success) {
      canvas.drawCircle(
        center,
        maxR * 0.42,
        Paint()..color = color.withValues(alpha: 0.14),
      );
    }
  }

  @override
  bool shouldRepaint(_FingerprintRingPainter old) =>
      old.progress != progress || old.color != color || old.state != state;
}

// ---------------------------------------------------------------------------
// PIN pad v2
// ---------------------------------------------------------------------------

/// لوحة رقم سري: نقاط، اهتزاز عند الخطأ، ومفتاح بصمة.
///
/// PIN pad v2. Collects [length] digits, renders seed dots that bloom as
/// digits land, shakes and clears on [error] (toggle it / bump [errorTick]),
/// and offers a biometric key + backspace (long-press clears all).
class SukoonPinPadV2 extends StatefulWidget {
  const SukoonPinPadV2({
    super.key,
    this.length = 4,
    this.title = 'أدخل الرقم السري',
    this.subtitle,
    this.errorText,
    this.errorTick = 0,
    this.showBiometricKey = true,
    this.onCompleted,
    this.onChanged,
    this.onBiometric,
    this.onForgot,
  });

  /// عدد الخانات — PIN length.
  final int length;
  final String title;
  final String? subtitle;

  /// رسالة خطأ — error message shown under the dots.
  final String? errorText;

  /// زد هذه القيمة لهزّ اللوحة ومسح الإدخال — bump to shake + clear.
  final int errorTick;

  /// إظهار مفتاح البصمة — show the biometric key.
  final bool showBiometricKey;

  /// اكتمل الإدخال — full PIN entered.
  final ValueChanged<String>? onCompleted;

  /// تغيّر الإدخال — digits changed.
  final ValueChanged<String>? onChanged;

  /// نُقر مفتاح البصمة — biometric key tapped.
  final VoidCallback? onBiometric;

  /// نسيت الرقم السري — forgot PIN tapped.
  final VoidCallback? onForgot;

  @override
  State<SukoonPinPadV2> createState() => _SukoonPinPadV2State();
}

class _SukoonPinPadV2State extends State<SukoonPinPadV2>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(SukoonPinPadV2 oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorTick != oldWidget.errorTick) {
      HapticFeedback.heavyImpact();
      setState(() => _pin = '');
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shake.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _press(String digit) {
    if (_pin.length >= widget.length) return;
    HapticFeedback.selectionClick();
    setState(() => _pin += digit);
    widget.onChanged?.call(_pin);
    if (_pin.length == widget.length) widget.onCompleted?.call(_pin);
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
    widget.onChanged?.call(_pin);
  }

  static const List<String> _arDigits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: '${widget.title}. أُدخل ${_pin.length} من ${widget.length}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(widget.title, style: context.textTheme.titleLarge),
          if (widget.subtitle != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Text(
              widget.subtitle!,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.xl),
          AnimatedBuilder(
            animation: _shake,
            builder: (BuildContext context, Widget? child) {
              final double dx =
                  math.sin(_shake.value * math.pi * 4) *
                  10 *
                  (1 - _shake.value);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < widget.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: SukoonSpacing.md),
                  AnimatedContainer(
                    duration: SukoonMotion.bloom,
                    curve: SukoonMotion.bloomCurve,
                    width: i < _pin.length ? 18 : 14,
                    height: i < _pin.length ? 18 : 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length
                          ? (widget.errorText != null
                                ? colors.error
                                : colors.secondary)
                          : Colors.transparent,
                      border: Border.all(
                        color: i < _pin.length
                            ? Colors.transparent
                            : colors.outline,
                        width: 1.6,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 28,
            child: widget.errorText == null
                ? null
                : Center(
                    child: Text(
                      widget.errorText!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ),
          ),
          // Digit grid (LTR order inside, like every phone keypad).
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final List<String> row in const <List<String>>[
                  <String>['1', '2', '3'],
                  <String>['4', '5', '6'],
                  <String>['7', '8', '9'],
                ])
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (final String d in row) _digitKey(context, d),
                    ],
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (widget.showBiometricKey)
                      _iconKey(
                        context,
                        icon: Icons.fingerprint,
                        label: 'البصمة',
                        onTap: widget.onBiometric,
                      )
                    else
                      const SizedBox(width: 76, height: 76),
                    _digitKey(context, '0'),
                    _iconKey(
                      context,
                      icon: Icons.backspace_outlined,
                      label: 'حذف',
                      onTap: _backspace,
                      onLongPress: () {
                        setState(() => _pin = '');
                        widget.onChanged?.call(_pin);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (widget.onForgot != null)
            Padding(
              padding: const EdgeInsets.only(top: SukoonSpacing.sm),
              child: GestureDetector(
                onTap: widget.onForgot,
                child: Text(
                  'نسيت الرقم السري؟',
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _digitKey(BuildContext context, String digit) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: 'رقم ${_arDigits[int.parse(digit)]}',
      child: Material(
        color: colors.surfaceContainerLow,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _press(digit),
          child: SizedBox(
            width: 76,
            height: 76,
            child: Center(
              child: Text(
                _arDigits[int.parse(digit)],
                style: context.textTheme.headlineSmall,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconKey(
    BuildContext context, {
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            width: 76,
            height: 76,
            child: Icon(icon, size: 28, color: context.colors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Session devices
// ---------------------------------------------------------------------------

/// جهاز جلسة مسجّلة — one signed-in session device.
class SukoonSessionDevice {
  const SukoonSessionDevice({
    required this.id,
    required this.name,
    required this.platform,
    required this.lastActiveLabel,
    this.locationLabel,
    this.isCurrent = false,
    this.icon = Icons.smartphone,
  });

  final String id;
  final String name;
  final String platform;

  /// آخر نشاط كنص جاهز — pre-formatted last-active label.
  final String lastActiveLabel;
  final String? locationLabel;

  /// هذا الجهاز — the current device (cannot be revoked).
  final bool isCurrent;
  final IconData icon;
}

/// قائمة أجهزة الجلسات مع إلغاء — session devices list with revoke.
///
/// The current device is pinned first with a seed badge; other devices get
/// a revoke action that asks for inline confirmation before calling
/// [onRevoke]. "Sign out everywhere else" footer when [onRevokeAllOthers].
class SukoonSessionDevicesList extends StatefulWidget {
  const SukoonSessionDevicesList({
    super.key,
    required this.devices,
    this.onRevoke,
    this.onRevokeAllOthers,
  });

  final List<SukoonSessionDevice> devices;

  /// إلغاء جلسة جهاز — revoke this device's session.
  final ValueChanged<SukoonSessionDevice>? onRevoke;

  /// تسجيل الخروج من كل الأجهزة الأخرى — revoke all other sessions.
  final VoidCallback? onRevokeAllOthers;

  @override
  State<SukoonSessionDevicesList> createState() =>
      _SukoonSessionDevicesListState();
}

class _SukoonSessionDevicesListState extends State<SukoonSessionDevicesList> {
  String? _confirmingId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final List<SukoonSessionDevice> sorted =
        List<SukoonSessionDevice>.of(widget.devices)..sort(
          (SukoonSessionDevice a, SukoonSessionDevice b) =>
              (b.isCurrent ? 1 : 0) - (a.isCurrent ? 1 : 0),
        );
    final bool hasOthers = sorted.any((SukoonSessionDevice d) => !d.isCurrent);
    return Semantics(
      container: true,
      label: 'الأجهزة المسجّلة، ${sorted.length} جهاز',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final SukoonSessionDevice d in sorted) ...<Widget>[
            _deviceTile(context, d),
            const SizedBox(height: SukoonSpacing.sm),
          ],
          if (hasOthers && widget.onRevokeAllOthers != null)
            Semantics(
              button: true,
              label: 'تسجيل الخروج من كل الأجهزة الأخرى',
              child: Material(
                color: colors.errorContainer,
                shape: const SukoonPetalBorder(radius: SukoonRadius.md),
                child: InkWell(
                  customBorder: const SukoonPetalBorder(
                    radius: SukoonRadius.md,
                  ),
                  onTap: widget.onRevokeAllOthers,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: SukoonSpacing.md,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.logout,
                          size: 20,
                          color: colors.onErrorContainer,
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        Text(
                          'تسجيل الخروج من كل الأجهزة الأخرى',
                          style: context.textTheme.labelLarge?.copyWith(
                            color: colors.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _deviceTile(BuildContext context, SukoonSessionDevice d) {
    final colors = context.colors;
    final bool confirming = _confirmingId == d.id;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: ShapeDecoration(
        color: d.isCurrent
            ? colors.primaryContainer.withValues(alpha: 0.55)
            : colors.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          side: BorderSide(
            color: d.isCurrent ? colors.primary : colors.outlineVariant,
          ),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: ShapeDecoration(
              color: colors.surface,
              shape: const SukoonPetalBorder(radius: SukoonRadius.sm),
            ),
            child: Icon(d.icon, color: colors.primary),
          ),
          const SizedBox(width: SukoonSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        d.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall,
                      ),
                    ),
                    if (d.isCurrent) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SukoonSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(
                            SukoonRadius.pill,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const SukoonSeedDot(size: 6),
                            const SizedBox(width: 4),
                            Text(
                              'هذا الجهاز',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: colors.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  <String>[
                    d.platform,
                    if (d.locationLabel != null) d.locationLabel!,
                    d.lastActiveLabel,
                  ].join(' • '),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!d.isCurrent && widget.onRevoke != null)
            confirming
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _miniAction(context, 'تأكيد الإلغاء', colors.error, () {
                        setState(() => _confirmingId = null);
                        widget.onRevoke!(d);
                      }),
                      _miniAction(
                        context,
                        'تراجع',
                        colors.onSurfaceVariant,
                        () => setState(() => _confirmingId = null),
                      ),
                    ],
                  )
                : _miniAction(
                    context,
                    'إلغاء الجلسة',
                    colors.error,
                    () => setState(() => _confirmingId = d.id),
                  ),
        ],
      ),
    );
  }

  Widget _miniAction(
    BuildContext context,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.xs,
              vertical: SukoonSpacing.xs,
            ),
            child: Text(
              label,
              style: context.textTheme.labelMedium?.copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Two-factor setup
// ---------------------------------------------------------------------------

/// إعداد التحقق بخطوتين: رمز مرسوم وإدخال رمز التأكيد.
///
/// Two-factor setup: a painted QR-like code (deterministic from [secret],
/// for layout/demo — swap in a real QR image via [qrChild] in production),
/// the manual secret key with copy action, and a 6-box code entry that
/// calls [onVerify] when complete.
class SukoonTwoFactorSetup extends StatefulWidget {
  const SukoonTwoFactorSetup({
    super.key,
    required this.secret,
    this.accountLabel = 'حساب سكون',
    this.qrChild,
    this.errorText,
    this.onVerify,
    this.onCopySecret,
  });

  /// المفتاح السري — TOTP secret (display + painted-code seed).
  final String secret;
  final String accountLabel;

  /// رمز QR حقيقي من المضيف — real QR widget from the host, if any.
  final Widget? qrChild;

  /// خطأ تحقق — verification error.
  final String? errorText;

  /// رمز مكتمل للتحقق — complete 6-digit code to verify.
  final ValueChanged<String>? onVerify;

  /// نسخ المفتاح — copy-secret tapped (host writes the clipboard).
  final VoidCallback? onCopySecret;

  @override
  State<SukoonTwoFactorSetup> createState() => _SukoonTwoFactorSetupState();
}

class _SukoonTwoFactorSetupState extends State<SukoonTwoFactorSetup> {
  final List<TextEditingController> _boxes =
      List<TextEditingController>.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List<FocusNode>.generate(
    6,
    (_) => FocusNode(),
  );

  @override
  void dispose() {
    for (final TextEditingController c in _boxes) {
      c.dispose();
    }
    for (final FocusNode n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _boxes.map((TextEditingController c) => c.text).join();

  void _onDigit(int i, String value) {
    final String digits = value.replaceAll(RegExp(r'[^0-9٠-٩]'), '');
    if (digits.length > 1) {
      // Paste: distribute across boxes.
      for (int k = 0; k < 6 && k < digits.length; k++) {
        _boxes[k].text = digits[k];
      }
      _nodes[math.min(digits.length, 5)].requestFocus();
    } else {
      _boxes[i].text = digits;
      if (digits.isNotEmpty && i < 5) _nodes[i + 1].requestFocus();
    }
    setState(() {});
    if (_code.length == 6) widget.onVerify?.call(_code);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: 'إعداد التحقق بخطوتين',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('التحقق بخطوتين', style: context.textTheme.titleLarge),
          const SizedBox(height: SukoonSpacing.xs),
          Text(
            'امسح الرمز بتطبيق المصادقة، ثم أدخل الرمز المكوّن من ٦ أرقام',
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Center(
            child: Container(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: SukoonPetalBorder(
                  side: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child:
                  widget.qrChild ??
                  CustomPaint(
                    size: const Size(176, 176),
                    painter: _QrLikePainter(seed: widget.secret.hashCode),
                  ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Center(
            child: Semantics(
              button: true,
              label: 'نسخ المفتاح السري',
              child: GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: widget.secret));
                  HapticFeedback.selectionClick();
                  widget.onCopySecret?.call();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SukoonSpacing.md,
                    vertical: SukoonSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          widget.secret,
                          style: context.textTheme.labelLarge?.copyWith(
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: SukoonSpacing.xs),
                      Icon(Icons.copy, size: 16, color: colors.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < 6; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: SukoonSpacing.xs),
                  if (i == 3) const SizedBox(width: SukoonSpacing.xs),
                  SizedBox(width: 46, height: 56, child: _codeBox(context, i)),
                ],
              ],
            ),
          ),
          if (widget.errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: SukoonSpacing.sm),
              child: Text(
                widget.errorText!,
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ),
          const SizedBox(height: SukoonSpacing.lg),
          SukoonAuthPrimaryButton(
            label: 'تفعيل التحقق بخطوتين',
            onTap: _code.length == 6
                ? () => widget.onVerify?.call(_code)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _codeBox(BuildContext context, int i) {
    final colors = context.colors;
    final bool filled = _boxes[i].text.isNotEmpty;
    return Container(
      decoration: ShapeDecoration(
        color: colors.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.sm,
          side: BorderSide(
            color: widget.errorText != null
                ? colors.error
                : filled
                ? colors.primary
                : colors.outlineVariant,
            width: filled ? 2 : 1,
          ),
        ),
      ),
      alignment: Alignment.center,
      child: EditableText(
        controller: _boxes[i],
        focusNode: _nodes[i],
        style: context.textTheme.titleLarge ?? const TextStyle(fontSize: 22),
        cursorColor: colors.primary,
        backgroundCursorColor: colors.surfaceContainerHighest,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
        ],
        onChanged: (String v) => _onDigit(i, v),
      ),
    );
  }
}

/// رمز QR مرسوم تقريبي — deterministic QR-like painted code (demo/layout).
class _QrLikePainter extends CustomPainter {
  const _QrLikePainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const int cells = 25;
    final double cell = size.width / cells;
    final math.Random rng = math.Random(seed);
    final Paint ink = Paint()..color = const Color(0xFF17211D);
    bool inFinder(int x, int y) =>
        (x < 8 && y < 8) ||
        (x >= cells - 8 && y < 8) ||
        (x < 8 && y >= cells - 8);
    for (int y = 0; y < cells; y++) {
      for (int x = 0; x < cells; x++) {
        if (inFinder(x, y)) continue;
        if (rng.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), ink);
        }
      }
    }
    void finder(double ox, double oy) {
      canvas.drawRect(Rect.fromLTWH(ox, oy, cell * 7, cell * 7), ink);
      canvas.drawRect(
        Rect.fromLTWH(ox + cell, oy + cell, cell * 5, cell * 5),
        Paint()..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3),
          Radius.circular(cell),
        ),
        ink,
      );
    }

    finder(0, 0);
    finder(size.width - cell * 7, 0);
    finder(0, size.height - cell * 7);
    // Golden seed dot in the centre.
    canvas.drawCircle(
      size.center(Offset.zero),
      cell * 1.1,
      Paint()..color = SukoonColors.lightSeed,
    );
  }

  @override
  bool shouldRepaint(_QrLikePainter old) => old.seed != seed;
}
