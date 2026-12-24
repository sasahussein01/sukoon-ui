// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonReview — ask for a store review at the right moment: after
// real use, never twice in a row, never on first launch. The gate
// logic is pure; persistence of counts stays with the host app (any
// store it already uses), so this package adds no storage opinion.

import 'package:in_app_review/in_app_review.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Pure "is now a good moment to ask?" gate. Unit-tested.
abstract final class SukoonReviewGate {
  /// True when every condition holds:
  ///
  /// * the user has not already reviewed ([alreadyReviewed]),
  /// * the app was launched at least [minLaunches] times,
  /// * the last ask (if any) was at least [cooldown] ago — stores
  ///   throttle anyway; asking rarely keeps the prompt meaningful.
  static bool shouldAsk({
    required int launchCount,
    DateTime? lastAskedAt,
    bool alreadyReviewed = false,
    int minLaunches = 3,
    Duration cooldown = const Duration(days: 90),
    DateTime? now,
  }) {
    if (alreadyReviewed) return false;
    if (launchCount < minLaunches) return false;
    if (lastAskedAt != null) {
      final DateTime at = now ?? DateTime.now();
      if (at.difference(lastAskedAt) < cooldown) return false;
    }
    return true;
  }
}

/// In-app review in two lines:
///
/// ```dart
/// await SukoonReview.maybeAsk(context, launchCount: launches);
/// ```
abstract final class SukoonReview {
  /// Whether the native review prompt can be shown here. Guarded.
  static Future<bool> isAvailable() =>
      sukoonDeviceGuard(() => InAppReview.instance.isAvailable(), false);

  /// Shows the native review prompt when available; otherwise (with
  /// [fallbackToStore]) opens the store listing. Returns whether a
  /// prompt/listing was actually presented. Never throws.
  ///
  /// Note: stores may silently suppress the prompt (quota) — a true
  /// result means "we asked", not "the user saw it".
  static Future<bool> ask({
    bool fallbackToStore = false,
    String? appStoreId,
    String? microsoftStoreId,
  }) async {
    if (await isAvailable()) {
      final bool asked = await sukoonDeviceGuard(() async {
        await InAppReview.instance.requestReview();
        return true;
      }, false);
      if (asked) return true;
    }
    if (fallbackToStore) {
      return openStore(
        appStoreId: appStoreId,
        microsoftStoreId: microsoftStoreId,
      );
    }
    return false;
  }

  /// Opens the store listing directly (e.g. from a «قيّم التطبيق»
  /// settings row). Guarded.
  static Future<bool> openStore({
    String? appStoreId,
    String? microsoftStoreId,
  }) => sukoonDeviceGuard(() async {
    await InAppReview.instance.openStoreListing(
      appStoreId: appStoreId,
      microsoftStoreId: microsoftStoreId,
    );
    return true;
  }, false);

  /// The right-moment version: checks [SukoonReviewGate.shouldAsk],
  /// optionally warms up with a gentle Sukoon sheet («يعجبك سكون؟»)
  /// so unhappy users are never pushed at the store, then asks.
  /// Returns whether the native prompt was requested — persist that
  /// moment as your new `lastAskedAt`.
  static Future<bool> maybeAsk(
    BuildContext? context, {
    required int launchCount,
    DateTime? lastAskedAt,
    bool alreadyReviewed = false,
    int minLaunches = 3,
    Duration cooldown = const Duration(days: 90),
    bool warmUpSheet = true,
    String warmUpTitle = 'يعجبك التطبيق؟',
    String warmUpBody = 'تقييمك يساعدنا نطوّر تجربة أهدأ وأجمل للجميع.',
  }) async {
    final bool gate = SukoonReviewGate.shouldAsk(
      launchCount: launchCount,
      lastAskedAt: lastAskedAt,
      alreadyReviewed: alreadyReviewed,
      minLaunches: minLaunches,
      cooldown: cooldown,
    );
    if (!gate) return false;
    if (warmUpSheet && context != null && context.mounted) {
      final bool happy = await sukoonDeviceShowSheet(
        context,
        builder: (BuildContext sheetContext) => SukoonDeviceSheet(
          icon: Icons.star_rounded,
          title: warmUpTitle,
          body: warmUpBody,
          primaryLabel: 'نعم، قيّم الآن',
          secondaryLabel: 'ليس الآن',
          onPrimary: () => Navigator.of(sheetContext).pop(true),
        ),
      );
      if (!happy) return false;
    }
    return ask();
  }
}
