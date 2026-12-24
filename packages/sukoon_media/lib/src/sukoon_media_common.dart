// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Shared building blocks for sukoon_media adapters: the calm "error seed"
// fallback shown whenever a plugin fails (missing permission, bad URL,
// unsupported platform, …) instead of crashing, plus small pure formatters.

import 'package:sukoon_ui/sukoon_ui.dart';

/// حالة خطأ هادئة على شكل بذرة — the graceful-failure surface shared by
/// every sukoon_media adapter.
///
/// Plugins fail in the real world: a denied camera permission, a dead
/// image URL, an undecodable Rive file. Adapters catch those failures and
/// render this seed (petal tile + golden seed dot + Arabic message +
/// optional retry) rather than throwing into the host app.
class SukoonMediaErrorSeed extends StatelessWidget {
  const SukoonMediaErrorSeed({
    super.key,
    this.message = 'تعذّر التحميل بهدوء',
    this.detail,
    this.icon = Icons.spa_rounded,
    this.onRetry,
    this.retryLabel = 'حاول مرة أخرى',
    this.compact = false,
  });

  /// Arabic headline, e.g. «تعذّر تحميل الصورة».
  final String message;

  /// Optional smaller explanation (never a raw stack trace).
  final String? detail;

  /// Icon inside the petal medallion.
  final IconData icon;

  /// When set, a retry button is shown.
  final VoidCallback? onRetry;

  /// Retry button label.
  final String retryLabel;

  /// Icon-only variant for tight slots (chips, thumbnails).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Widget medallion = Container(
      width: compact ? 40 : 56,
      height: compact ? 40 : 56,
      decoration: ShapeDecoration(
        color: colors.primaryContainer,
        shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Icon(icon, color: colors.onPrimaryContainer, size: compact ? 20 : 27),
          const PositionedDirectional(
            end: 7,
            bottom: 7,
            child: SukoonSeedDot(size: 6),
          ),
        ],
      ),
    );
    if (compact) {
      return Semantics(
        label: message,
        child: Center(child: medallion),
      );
    }
    return Semantics(
      label: message,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(SukoonSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              medallion,
              const SizedBox(height: SukoonSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.titleSmall,
              ),
              if (detail != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.xxs),
                Text(
                  detail!,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall,
                ),
              ],
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.sm),
                FilledButton.tonalIcon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(retryLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// تنسيق مدة للعرض — `m:ss` under an hour, `h:mm:ss` above it.
///
/// Pure logic (unit-tested): negative durations clamp to zero.
String sukoonFormatDuration(Duration duration) {
  final Duration d = duration.isNegative ? Duration.zero : duration;
  final int hours = d.inHours;
  final int minutes = d.inMinutes.remainder(60);
  final int seconds = d.inSeconds.remainder(60);
  final String ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$ss';
  }
  return '$minutes:$ss';
}

/// تنسيق حجم ملف بالعربية — Arabic file-size label (`٢٫٤ م.ب` style units,
/// Latin digits so sizes stay scannable next to file names).
///
/// Pure logic (unit-tested).
String sukoonFormatBytes(int bytes) {
  if (bytes < 0) return '0 بايت';
  const List<String> units = <String>['بايت', 'ك.ب', 'م.ب', 'ج.ب', 'ت.ب'];
  double value = bytes.toDouble();
  int unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final String number = unit == 0
      ? value.toInt().toString()
      : value.toStringAsFixed(value >= 100 ? 0 : 1);
  return '$number ${units[unit]}';
}

/// نسبة تقدّم آمنة ٠..١ — safe 0..1 progress fraction for seek bars.
///
/// Pure logic (unit-tested): zero/unknown duration yields 0, positions
/// past the end clamp to 1.
double sukoonProgressFraction(Duration position, Duration duration) {
  final int total = duration.inMilliseconds;
  if (total <= 0) return 0;
  return (position.inMilliseconds / total).clamp(0.0, 1.0);
}
