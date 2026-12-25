// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// أساسيات ML سكون — shared guarded-result types for every sukoon_ml
// adapter. ML Kit only runs on Android/iOS with downloaded models, so
// every call returns a [SukoonMlResult] instead of throwing: success,
// or a calm Arabic failure the UI can render as an error seed.

import 'package:flutter/foundation.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// وضع تشغيل محولات ML — live on-device models, or deterministic mock
/// data for previews, tests and unsupported platforms.
enum SukoonMlMode {
  /// النماذج الحقيقية على الجهاز (Android/iOS فقط).
  live,

  /// بيانات تجريبية عربية ثابتة — للمعاينة والاختبارات.
  mock,
}

/// نتيجة محروسة لأي عملية ML — never throws across the API boundary.
sealed class SukoonMlResult<T> {
  const SukoonMlResult();

  /// هل نجحت العملية؟
  bool get isSuccess => this is SukoonMlSuccess<T>;

  /// القيمة عند النجاح، وإلا null.
  T? get valueOrNull =>
      this is SukoonMlSuccess<T> ? (this as SukoonMlSuccess<T>).value : null;

  /// رسالة الخطأ العربية عند الفشل، وإلا null.
  String? get errorOrNull =>
      this is SukoonMlFailure<T> ? (this as SukoonMlFailure<T>).message : null;

  /// يحوّل قيمة النجاح مع إبقاء الفشل كما هو.
  SukoonMlResult<R> map<R>(R Function(T value) convert) {
    return switch (this) {
      SukoonMlSuccess<T>(:final T value) =>
        SukoonMlSuccess<R>(convert(value), isMock: isMock),
      SukoonMlFailure<T>(:final String message, :final Object? cause) =>
        SukoonMlFailure<R>(message, cause: cause),
    };
  }

  /// هل جاءت النتيجة من الوضع التجريبي؟
  bool get isMock => switch (this) {
        SukoonMlSuccess<T>(:final bool isMock) => isMock,
        SukoonMlFailure<T>() => false,
      };
}

/// نجاح عملية ML.
final class SukoonMlSuccess<T> extends SukoonMlResult<T> {
  const SukoonMlSuccess(this.value, {this.isMock = false});

  /// القيمة الناتجة.
  final T value;

  /// هل القيمة تجريبية (mock)؟
  @override
  final bool isMock;
}

/// فشل هادئ لعملية ML مع رسالة عربية جاهزة للعرض.
final class SukoonMlFailure<T> extends SukoonMlResult<T> {
  const SukoonMlFailure(this.message, {this.cause});

  /// رسالة عربية للمستخدم (بلا تفاصيل تقنية).
  final String message;

  /// السبب الأصلي للتشخيص (لا يُعرض للمستخدم).
  final Object? cause;
}

/// رسائل عربية موحّدة لأعطال ML.
abstract final class SukoonMlMessages {
  /// المنصة لا تدعم ML Kit.
  static const String unsupportedPlatform =
      'الذكاء على الجهاز متاح على أندرويد وآيفون فقط';

  /// النموذج غير جاهز/يحتاج تنزيلاً.
  static const String modelNotReady =
      'نموذج الذكاء لم يجهز بعد — تحقق من الاتصال وحاول مجدداً';

  /// فشل عام.
  static const String genericFailure = 'تعذّر إتمام التحليل بهدوء';

  /// لم يُعثر على شيء في الصورة.
  static const String nothingFound = 'لم نجد شيئاً واضحاً في الصورة';

  /// صورة غير صالحة.
  static const String invalidImage = 'الصورة غير صالحة للتحليل';
}

/// توفّر ML Kit على المنصة الحالية — Android/iOS only. [override] lets
/// tests and previews force a value without touching the platform.
abstract final class SukoonMlAvailability {
  /// تجاوز اختياري للاختبارات/المعاينة.
  static bool? override;

  /// هل ML Kit مدعوم هنا؟
  static bool get isSupported {
    if (override != null) return override!;
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }
}

/// يحوّل أي خطأ لرسالة عربية هادئة — model/download problems get the
/// actionable message, everything else the generic one.
String sukoonMlArabicError(Object error) {
  final String text = error.toString().toLowerCase();
  if (text.contains('model') ||
      text.contains('download') ||
      text.contains('not ready') ||
      text.contains('unavailable')) {
    return SukoonMlMessages.modelNotReady;
  }
  if (text.contains('invalid') || text.contains('image')) {
    return SukoonMlMessages.invalidImage;
  }
  return SukoonMlMessages.genericFailure;
}

/// بذرة خطأ ML عربية — the graceful-failure surface for ML adapters:
/// petal tile + golden seed + Arabic message + optional retry.
class SukoonMlErrorSeed extends StatelessWidget {
  const SukoonMlErrorSeed({
    super.key,
    this.message = SukoonMlMessages.genericFailure,
    this.icon = Icons.psychology_rounded,
    this.onRetry,
    this.retryLabel = 'حاول مرة أخرى',
  });

  /// رسالة عربية.
  final String message;

  /// أيقونة داخل البتلة.
  final IconData icon;

  /// زر إعادة المحاولة عند توفره.
  final VoidCallback? onRetry;

  /// نص زر إعادة المحاولة.
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      label: message,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(SukoonSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: ShapeDecoration(
                  color: colors.primaryContainer,
                  shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Icon(icon, color: colors.onPrimaryContainer, size: 27),
                    const PositionedDirectional(
                      end: 7,
                      bottom: 7,
                      child: SukoonSeedDot(size: 6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SukoonSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.theme.textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.sm),
                TextButton(onPressed: onRetry, child: Text(retryLabel)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
