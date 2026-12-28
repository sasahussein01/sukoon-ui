// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:sukoon_ui/sukoon_ui.dart';

/// Supplies a [BuildContext] on demand — typically
/// `() => navigatorKey.currentContext`, so data-layer objects created
/// outside the widget tree can still reach the Sukoon Island.
typedef SukoonContextProvider = BuildContext? Function();

/// Handle for a persistent "loading" Island shown by
/// [SukoonIslandFeedback.loading]. Call [dismiss] when work finishes;
/// dismissing twice (or after the app tore down) is a safe no-op.
class SukoonLoadingIsland {
  SukoonLoadingIsland._(this._dismissActivity);

  // Stored as a callback, not as the Island live-activity handle type:
  // sukoon_ui hides that handle from its public export because the v18
  // multi-activity data class reuses the name SukoonLiveActivity, so the
  // handle type cannot be named here. The inferred handle's dismiss
  // tear-off carries the same behavior.
  final void Function()? _dismissActivity;
  bool _dismissed = false;

  /// Whether the Island is actually on screen.
  bool get isShowing => _dismissActivity != null && !_dismissed;

  /// End the loading Island.
  void dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    try {
      _dismissActivity?.call();
    } catch (_) {
      // Guarded: feedback must never crash the data layer.
    }
  }
}

/// تغذية راجعة عبر جزيرة سكون — guarded Island feedback for the data
/// layer.
///
/// Every method is *guarded graceful*: a null/unmounted context, a
/// missing `SukoonIslandHost`, or a missing overlay simply returns
/// `false` instead of throwing. Network code can therefore report
/// progress without knowing anything about the widget tree. Enable the
/// Island once with `SukoonApp(island: true, …)` (or
/// [SukoonRiverpodApp], which does it for you).
abstract final class SukoonIslandFeedback {
  static BuildContext? _resolve(SukoonContextProvider? provider) {
    try {
      final BuildContext? context = provider?.call();
      if (context == null || !context.mounted) return null;
      return context;
    } catch (_) {
      return null;
    }
  }

  /// Show an error Island (Arabic by default). Returns whether it was
  /// actually delivered.
  static bool error(
    SukoonContextProvider? contextProvider,
    String message, {
    String title = 'حدث خطأ',
    String category = 'الشبكة',
  }) {
    final BuildContext? context = _resolve(contextProvider);
    if (context == null) return false;
    try {
      SukoonNotify.show(
        context,
        SukoonNotification(
          id: 'sukoon-data-error-${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          body: message,
          icon: Icons.cloud_off_rounded,
          category: category,
          priority: SukoonNotifyPriority.high,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Show a success Island. Returns whether it was delivered.
  static bool success(SukoonContextProvider? contextProvider, String message) {
    final BuildContext? context = _resolve(contextProvider);
    if (context == null) return false;
    try {
      SukoonIsland.success(context, message);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Show a calm informational Island (e.g. "reconnecting…").
  static bool info(
    SukoonContextProvider? contextProvider,
    String message, {
    IconData icon = Icons.wifi_rounded,
    String category = 'الاتصال',
  }) {
    final BuildContext? context = _resolve(contextProvider);
    if (context == null) return false;
    try {
      SukoonNotify.show(
        context,
        SukoonNotification(
          id: 'sukoon-data-info-${DateTime.now().microsecondsSinceEpoch}',
          title: message,
          icon: icon,
          category: category,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Start a persistent loading Island with a spinner; dismiss the
  /// returned handle when the work settles. When no context/Island is
  /// available the handle is inert ([SukoonLoadingIsland.isShowing] is
  /// false) and [SukoonLoadingIsland.dismiss] is still safe.
  static SukoonLoadingIsland loading(
    SukoonContextProvider? contextProvider,
    String message,
  ) {
    final BuildContext? context = _resolve(contextProvider);
    if (context == null) return SukoonLoadingIsland._(null);
    try {
      final activity = SukoonIsland.liveActivity(
        context,
        SukoonIslandContent(
          id: 'sukoon-data-loading-${DateTime.now().microsecondsSinceEpoch}',
          priority: SukoonIslandPriority.low,
          compact: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFF7FD1B9),
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Flexible(
                child: Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: SukoonType.arabicFamily,
                    fontFamilyFallback: <String>[SukoonType.latinFamily],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      return SukoonLoadingIsland._(activity.dismiss);
    } catch (_) {
      return SukoonLoadingIsland._(null);
    }
  }
}
