// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonBiometric — fingerprint / face unlock in one line, with a
// Sukoon-styled prompt sheet in front of the OS dialog and an Island
// confirmation behind it. Unsupported devices simply report false.

import 'package:local_auth/local_auth.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';
import 'haptics.dart';

/// How an authentication attempt ended, Arabic-labelled.
enum SukoonBiometricResult {
  success('تم التحقق من هويتك'),
  failed('لم يتم التعرف عليك — حاول مرة أخرى'),
  cancelled('أُلغيت عملية التحقق'),
  unavailable('التحقق البيومتري غير متاح على هذا الجهاز'),
  notEnrolled('لا توجد بصمة أو وجه مسجّل على الجهاز'),
  lockedOut('التحقق مقفل مؤقتًا — حاول لاحقًا'),
  error('حدث خطأ أثناء التحقق');

  const SukoonBiometricResult(this.arabicMessage);

  /// Arabic message safe to show the user.
  final String arabicMessage;
}

/// Full outcome of [SukoonBiometric.authenticateDetailed].
class SukoonBiometricOutcome {
  const SukoonBiometricOutcome(this.result, {this.types = const []});

  /// What happened.
  final SukoonBiometricResult result;

  /// Biometric kinds the device offers (when known).
  final List<BiometricType> types;

  /// Shorthand for `result == SukoonBiometricResult.success`.
  bool get ok => result == SukoonBiometricResult.success;

  /// Arabic message for the result.
  String get arabicMessage => result.arabicMessage;
}

/// Biometrics in one line:
///
/// ```dart
/// if (await SukoonBiometric.prompt(context, reason: 'تأكيد الدفع')) { … }
/// final ok = await SukoonBiometric.authenticate();
/// ```
abstract final class SukoonBiometric {
  static LocalAuthentication? _auth;

  static LocalAuthentication get _plugin => _auth ??= LocalAuthentication();

  /// Whether this device can do biometric (or device-credential)
  /// authentication at all. Guarded false on desktop/tests.
  static Future<bool> isAvailable() => sukoonDeviceGuard(() async {
    final bool supported = await _plugin.isDeviceSupported();
    if (!supported) return false;
    final bool canCheck = await _plugin.canCheckBiometrics;
    final List<BiometricType> types = await _plugin.getAvailableBiometrics();
    return canCheck || types.isNotEmpty;
  }, false);

  /// Enrolled biometric kinds (face / fingerprint / iris / weak /
  /// strong). Empty when unavailable. Guarded.
  static Future<List<BiometricType>> types() => sukoonDeviceGuard(
    () => _plugin.getAvailableBiometrics(),
    const <BiometricType>[],
  );

  /// Arabic name for a biometric kind. Pure.
  static String arabicName(BiometricType type) => switch (type) {
    BiometricType.face => 'التعرف على الوجه',
    BiometricType.fingerprint => 'بصمة الإصبع',
    BiometricType.iris => 'بصمة العين',
    BiometricType.weak => 'التحقق البيومتري',
    BiometricType.strong => 'التحقق البيومتري القوي',
  };

  /// Icon for the best available biometric kind. Pure.
  static IconData iconFor(List<BiometricType> types) {
    if (types.contains(BiometricType.face)) {
      return Icons.face_retouching_natural_rounded;
    }
    if (types.contains(BiometricType.iris)) {
      return Icons.remove_red_eye_rounded;
    }
    return Icons.fingerprint_rounded;
  }

  /// Maps a local_auth error code onto [SukoonBiometricResult]. Pure.
  static SukoonBiometricResult mapError(
    LocalAuthExceptionCode code,
  ) => switch (code) {
    LocalAuthExceptionCode.userCanceled ||
    LocalAuthExceptionCode.systemCanceled ||
    LocalAuthExceptionCode.timeout => SukoonBiometricResult.cancelled,
    LocalAuthExceptionCode.noBiometricsEnrolled =>
      SukoonBiometricResult.notEnrolled,
    LocalAuthExceptionCode.noCredentialsSet =>
      SukoonBiometricResult.notEnrolled,
    LocalAuthExceptionCode.biometricLockout ||
    LocalAuthExceptionCode.temporaryLockout => SukoonBiometricResult.lockedOut,
    LocalAuthExceptionCode.noBiometricHardware ||
    LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
    LocalAuthExceptionCode.uiUnavailable ||
    LocalAuthExceptionCode.authInProgress => SukoonBiometricResult.unavailable,
    _ => SukoonBiometricResult.error,
  };

  /// Authenticate and report the full outcome. Never throws.
  static Future<SukoonBiometricOutcome> authenticateDetailed({
    String reason = 'تأكيد هويتك للمتابعة',
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
  }) async {
    final List<BiometricType> available = await types();
    try {
      final bool ok = await _plugin.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        sensitiveTransaction: sensitiveTransaction,
        persistAcrossBackgrounding: true,
      );
      return SukoonBiometricOutcome(
        ok ? SukoonBiometricResult.success : SukoonBiometricResult.failed,
        types: available,
      );
    } on LocalAuthException catch (e) {
      return SukoonBiometricOutcome(mapError(e.code), types: available);
    } catch (_) {
      return SukoonBiometricOutcome(
        SukoonBiometricResult.unavailable,
        types: available,
      );
    }
  }

  /// Authenticate → plain bool. The two-line version.
  static Future<bool> authenticate({
    String reason = 'تأكيد هويتك للمتابعة',
    bool biometricOnly = false,
  }) async => (await authenticateDetailed(
    reason: reason,
    biometricOnly: biometricOnly,
  )).ok;

  /// The full Sukoon flow: explanation sheet → OS biometric dialog →
  /// Island confirmation. Resolves true only on success; cancel,
  /// failure and unsupported devices all resolve false (with an
  /// Arabic explanation on the sheet / Island, never a crash).
  static Future<bool> prompt(
    BuildContext context, {
    String title = 'تأكيد الهوية',
    String reason = 'استخدم بصمتك أو وجهك للمتابعة بأمان',
    bool biometricOnly = false,
    bool islandConfirmation = true,
    SukoonNotifyCenter? center,
  }) async {
    final List<BiometricType> available = await types();
    if (!context.mounted) return false;
    bool? outcome;
    await sukoonDeviceShowSheet(
      context,
      builder: (BuildContext sheetContext) => SukoonBiometricSheet(
        title: title,
        reason: reason,
        types: available,
        onAuthenticate: () async {
          final SukoonBiometricOutcome result = await authenticateDetailed(
            reason: reason,
            biometricOnly: biometricOnly,
          );
          outcome = result.ok;
          return result;
        },
      ),
    );
    final bool ok = outcome ?? false;
    if (islandConfirmation && context.mounted) {
      if (ok) {
        await SukoonRichHaptics.play(SukoonRichHapticPattern.success);
        if (!context.mounted) return ok;
        sukoonDeviceNotify(
          context,
          id: 'sukoon-device-biometric-ok',
          title: 'تم التحقق من هويتك',
          icon: iconFor(available),
          category: 'الأمان',
          center: center,
          duration: const Duration(seconds: 3),
        );
      } else if (outcome != null) {
        await SukoonRichHaptics.play(SukoonRichHapticPattern.error);
      }
    }
    return ok;
  }
}

/// The Sukoon-styled biometric prompt sheet. Embed it in your own
/// sheet, or let [SukoonBiometric.prompt] present it. [onAuthenticate]
/// performs the actual OS check; the sheet shows busy / error states
/// and pops `true` on success.
class SukoonBiometricSheet extends StatefulWidget {
  const SukoonBiometricSheet({
    super.key,
    this.title = 'تأكيد الهوية',
    this.reason = 'استخدم بصمتك أو وجهك للمتابعة بأمان',
    this.types = const <BiometricType>[],
    this.onAuthenticate,
    this.primaryLabel,
    this.cancelLabel = 'إلغاء',
  });

  /// Sheet headline.
  final String title;

  /// Why authentication is needed.
  final String reason;

  /// Available kinds (drives icon + primary label).
  final List<BiometricType> types;

  /// Runs the OS authentication. Defaults to
  /// [SukoonBiometric.authenticateDetailed] with [reason].
  final Future<SukoonBiometricOutcome> Function()? onAuthenticate;

  /// Primary button label; defaults from [types]
  /// («تأكيد ببصمة الإصبع» / «تأكيد بالوجه» / «تأكيد»).
  final String? primaryLabel;

  /// Cancel label.
  final String cancelLabel;

  @override
  State<SukoonBiometricSheet> createState() => _SukoonBiometricSheetState();
}

class _SukoonBiometricSheetState extends State<SukoonBiometricSheet> {
  bool _busy = false;
  String? _error;

  String get _label {
    if (widget.primaryLabel != null) return widget.primaryLabel!;
    if (widget.types.contains(BiometricType.face)) return 'تأكيد بالوجه';
    if (widget.types.contains(BiometricType.fingerprint)) {
      return 'تأكيد ببصمة الإصبع';
    }
    return 'تأكيد الهوية';
  }

  Future<void> _run() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final SukoonBiometricOutcome outcome =
        await (widget.onAuthenticate?.call() ??
            SukoonBiometric.authenticateDetailed(reason: widget.reason));
    if (!mounted) return;
    if (outcome.ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = outcome.arabicMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SukoonDeviceSheet(
      icon: SukoonBiometric.iconFor(widget.types),
      title: widget.title,
      body: widget.reason,
      primaryLabel: _label,
      secondaryLabel: widget.cancelLabel,
      busy: _busy,
      errorText: _error,
      onPrimary: _run,
    );
  }
}
