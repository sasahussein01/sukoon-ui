// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Shared plumbing for sukoon_device: graceful guards (every plugin call
// is wrapped so desktop / tests / unsupported platforms degrade to a
// calm no-op instead of crashing), Arabic digit formatting, and the
// one-call Island / sheet presentation every adapter shares.

import 'package:sukoon_ui/sukoon_ui.dart';

/// Runs [body]; on any error (missing plugin, unsupported platform,
/// permission refusal, …) returns [fallback] instead of throwing.
///
/// This is the contract of the whole package: device APIs never crash
/// the host app — they report "unavailable" and the UI stays calm.
Future<T> sukoonDeviceGuard<T>(Future<T> Function() body, T fallback) async {
  try {
    return await body();
  } catch (_) {
    return fallback;
  }
}

/// Synchronous twin of [sukoonDeviceGuard].
T sukoonDeviceGuardSync<T>(T Function() body, T fallback) {
  try {
    return body();
  } catch (_) {
    return fallback;
  }
}

/// Arabic-Indic digits: `42` → «٤٢». Pure.
String sukoonArabicDigits(Object value) => value.toString().replaceAllMapped(
  RegExp('[0-9]'),
  (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
);

/// Whether a [SukoonIslandHost] sits above [context] (so Island
/// presentations land in the pill instead of the banner fallback).
bool sukoonDeviceHasIslandHost(BuildContext context) => sukoonDeviceGuardSync(
  () => context.findAncestorWidgetOfExactType<SukoonIslandHost>() != null,
  false,
);

/// One-call Sukoon notification: routes to the Island when a host is
/// present, otherwise to the floating banner, and stores the item in
/// [center] when one is supplied. Never throws; a dead [context] is a
/// silent no-op.
void sukoonDeviceNotify(
  BuildContext? context, {
  required String id,
  required String title,
  String body = '',
  IconData icon = Icons.notifications_rounded,
  String category = 'النظام',
  SukoonNotifyPriority priority = SukoonNotifyPriority.normal,
  SukoonNotifyCenter? center,
  VoidCallback? onTap,
  Duration duration = const Duration(seconds: 5),
}) {
  final SukoonNotification notification = SukoonNotification(
    id: id,
    title: title,
    body: body,
    icon: icon,
    category: category,
    appName: 'سكون',
    priority: priority,
    onTap: onTap,
  );
  if (context == null || !context.mounted) {
    center?.add(notification);
    return;
  }
  sukoonDeviceGuardSync(() {
    SukoonNotify.show(
      context,
      notification,
      center: center,
      duration: duration,
    );
    return true;
  }, false);
}

/// The shared Sukoon-styled explanation sheet used by the biometric and
/// permission prompts: petal medallion icon, Arabic title/body, one
/// emphasised primary action and a quiet cancel. RTL-aware by
/// construction (directional layout only).
class SukoonDeviceSheet extends StatelessWidget {
  const SukoonDeviceSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel = 'إلغاء',
    this.onSecondary,
    this.busy = false,
    this.errorText,
    this.footer,
  });

  /// Medallion icon (fingerprint, camera, location, …).
  final IconData icon;

  /// Sheet headline, Arabic by default at every call site.
  final String title;

  /// Why the app is asking — one calm sentence.
  final String body;

  /// Emphasised action label, e.g. «السماح» / «تأكيد بالبصمة».
  final String primaryLabel;

  /// Primary action; the sheet owner decides when to pop.
  final VoidCallback? onPrimary;

  /// Quiet action label.
  final String secondaryLabel;

  /// Secondary action; defaults to popping with `false`.
  final VoidCallback? onSecondary;

  /// Shows a spinner inside the primary button and disables actions.
  final bool busy;

  /// Optional inline error (Arabic), shown under the body.
  final String? errorText;

  /// Optional extra content under the buttons.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    // Directional layout only: the sheet follows the ambient
    // Directionality (Arabic RTL in Sukoon apps) automatically.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: ShapeDecoration(
              color: scheme.primaryContainer,
              shape: const SukoonPetalBorder(radius: 24, seedRadius: 10),
            ),
            child: Icon(icon, size: 32, color: scheme.onPrimaryContainer),
          ),
        ),
        const SizedBox(height: SukoonSpacing.md),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: SukoonSpacing.xs),
        Text(
          body,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            errorText!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
        const SizedBox(height: SukoonSpacing.lg),
        FilledButton(
          onPressed: busy ? null : onPrimary,
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                )
              : Text(primaryLabel),
        ),
        const SizedBox(height: SukoonSpacing.xs),
        TextButton(
          onPressed: busy
              ? null
              : (onSecondary ?? () => Navigator.of(context).pop(false)),
          child: Text(secondaryLabel),
        ),
        if (footer != null) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          footer!,
        ],
      ],
    );
  }
}

/// Shows [SukoonDeviceSheet] as a Sukoon bottom sheet. Resolves to
/// `true` when the primary action completed the flow, `false` on
/// cancel / dismiss, and never throws.
Future<bool> sukoonDeviceShowSheet(
  BuildContext context, {
  required WidgetBuilder builder,
}) async {
  if (!context.mounted) return false;
  final bool? result = await sukoonDeviceGuard<bool?>(
    () => SukoonSheets.show<bool>(context, builder: builder),
    null,
  );
  return result ?? false;
}
