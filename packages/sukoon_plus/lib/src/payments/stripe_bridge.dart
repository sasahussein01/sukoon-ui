// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// جسر Stripe — مشغّل Payment Sheet محمي. المفتاح القابل للنشر فقط في
// التطبيق؛ إنشاء PaymentIntent وسرّه على خادمك حصرًا.
// Stripe bridge — a guarded Payment Sheet launcher. Only the
// publishable key belongs in the app; PaymentIntent creation and the
// secret key stay on your server, which hands the app a client secret.

import 'package:flutter_stripe/flutter_stripe.dart' as stripe;
import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';

/// نتيجة محاولة دفع Stripe.
enum SukoonStripeOutcome { paid, cancelled, failed, needsConfig, mockPaid }

/// إعدادات Stripe. بدون مفتاح قابل للنشر يبقى الوضع تجريبيًا آمنًا.
/// Stripe config. Without a publishable key it stays safely in mock.
class SukoonStripeConfig {
  const SukoonStripeConfig({
    this.mode = SukoonPlusMode.mock,
    this.publishableKey,
    this.merchantDisplayName = 'سكون',
    this.merchantIdentifier,
    this.urlScheme,
    this.mockDelay = const Duration(milliseconds: 500),
  });

  final SukoonPlusMode mode;

  /// المفتاح القابل للنشر `pk_…` فقط — لا تضع المفتاح السرّي أبدًا.
  final String? publishableKey;
  final String merchantDisplayName;

  /// معرّف Apple Pay (اختياري).
  final String? merchantIdentifier;

  /// مخطط إعادة التوجيه لطرق دفع مثل iDEAL (اختياري).
  final String? urlScheme;
  final Duration mockDelay;

  bool get isConfigured =>
      mode == SukoonPlusMode.live &&
      publishableKey != null &&
      publishableKey!.startsWith('pk_');
}

/// مشغّل Payment Sheet محمي: تهيئة كسولة، ولا انهيار بدون إعداد.
/// Guarded Payment Sheet launcher: lazy init, never crashes unconfigured.
class SukoonStripe {
  SukoonStripe({this.config = const SukoonStripeConfig()});

  final SukoonStripeConfig config;
  bool _initialized = false;

  SukoonPlusStatus get status => config.mode == SukoonPlusMode.mock
      ? SukoonPlusStatus.mockReady
      : config.isConfigured
      ? SukoonPlusStatus.ready
      : SukoonPlusStatus.needsConfig;

  /// تهيئة Stripe (مرة واحدة، محمية).
  Future<bool> ensureInitialized() async {
    if (_initialized) return true;
    if (!config.isConfigured) return false;
    try {
      stripe.Stripe.publishableKey = config.publishableKey!;
      if (config.merchantIdentifier != null) {
        stripe.Stripe.merchantIdentifier = config.merchantIdentifier;
      }
      if (config.urlScheme != null) {
        stripe.Stripe.urlScheme = config.urlScheme;
      }
      await stripe.Stripe.instance.applySettings();
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// عرض Payment Sheet لسرّ عميل جاء من خادمك.
  /// Presents the Payment Sheet for a client secret from your server.
  /// In mock mode (default) it simulates a successful payment.
  Future<SukoonStripeOutcome> pay({
    required Future<String?> Function() clientSecretProvider,
  }) async {
    if (config.mode == SukoonPlusMode.mock) {
      if (config.mockDelay > Duration.zero) {
        await Future<void>.delayed(config.mockDelay);
      }
      return SukoonStripeOutcome.mockPaid;
    }
    if (!await ensureInitialized()) {
      return SukoonStripeOutcome.needsConfig;
    }
    try {
      final String? secret = await clientSecretProvider();
      if (secret == null || secret.isEmpty) {
        return SukoonStripeOutcome.failed;
      }
      await stripe.Stripe.instance.initPaymentSheet(
        paymentSheetParameters: stripe.SetupPaymentSheetParameters(
          paymentIntentClientSecret: secret,
          merchantDisplayName: config.merchantDisplayName,
        ),
      );
      await stripe.Stripe.instance.presentPaymentSheet();
      return SukoonStripeOutcome.paid;
    } on stripe.StripeException catch (e) {
      return e.error.code == stripe.FailureCode.Canceled
          ? SukoonStripeOutcome.cancelled
          : SukoonStripeOutcome.failed;
    } catch (_) {
      return SukoonStripeOutcome.failed;
    }
  }
}

/// بطاقة دفع بالبطاقة عبر Stripe مع حالة ورسالة نتيجة عربية.
/// Card-payment card via Stripe, with status and Arabic result text.
class SukoonStripeCard extends StatefulWidget {
  const SukoonStripeCard({
    super.key,
    this.stripeBridge,
    this.amountLabelAr = '٤٩ ج.م',
    this.clientSecretProvider,
  });

  final SukoonStripe? stripeBridge;
  final String amountLabelAr;

  /// يجلب سرّ العميل من خادمك؛ بدونه يعمل التجريبي فقط.
  final Future<String?> Function()? clientSecretProvider;

  @override
  State<SukoonStripeCard> createState() => _SukoonStripeCardState();
}

class _SukoonStripeCardState extends State<SukoonStripeCard> {
  late final SukoonStripe _stripe = widget.stripeBridge ?? SukoonStripe();
  bool _busy = false;
  String? _messageAr;

  Future<void> _pay() async {
    setState(() {
      _busy = true;
      _messageAr = null;
    });
    final SukoonStripeOutcome outcome = await _stripe.pay(
      clientSecretProvider: widget.clientSecretProvider ?? () async => null,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _messageAr = switch (outcome) {
        SukoonStripeOutcome.paid => 'تم الدفع بنجاح، شكرًا لك',
        SukoonStripeOutcome.mockPaid => 'دفع تجريبي ناجح (بدون خصم فعلي)',
        SukoonStripeOutcome.cancelled => 'أُلغيت عملية الدفع',
        SukoonStripeOutcome.failed => 'تعذّر إتمام الدفع، حاول مجددًا',
        SukoonStripeOutcome.needsConfig =>
          'الدفع بالبطاقة يحتاج إعداد Stripe من المطوّر',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return SukoonPlusCard(
      titleAr: 'الدفع بالبطاقة',
      subtitleAr: 'Visa وMastercard وApple Pay عبر Stripe',
      icon: Icons.credit_card_rounded,
      status: _stripe.status,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.lock_rounded, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'المبلغ: ${widget.amountLabelAr} — بيانات البطاقة لا تمرّ '
                  'بتطبيقنا أبدًا',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _pay,
            child: Text(_busy ? 'جارٍ فتح الدفع…' : 'ادفع بالبطاقة'),
          ),
          if (_messageAr != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(_messageAr!),
          ],
        ],
      ),
    );
  }
}
