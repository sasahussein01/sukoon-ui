/// Sukoon Pay Plus (v73) — Apple Pay / Google Pay sheets and
/// RevenueCat subscriptions. Host supplies merchant IDs, store
/// products and RevenueCat keys.
///
/// Egypt note: there is no maintained Paymob/Fawry pub package.
/// Use their server-side REST APIs + a WebView checkout from your
/// backend; never put secret keys in the app. See README recipe.
library;

import 'package:pay/pay.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

const sukoonPayPlusVersion = '73.0.0';

/// Apple/Google Pay button in Sukoon checkout styling. The host
/// provides the payment configuration JSON for its merchant.
class SukoonWalletPayButton extends StatelessWidget {
  const SukoonWalletPayButton({
    super.key,
    required this.paymentConfigurationJson,
    required this.items,
    required this.onResult,
    this.onError,
  });
  final String paymentConfigurationJson;
  final List<PaymentItem> items;
  final void Function(Map<String, dynamic> result) onResult;
  final void Function(Object? error)? onError;

  @override
  Widget build(BuildContext context) {
    return GooglePayButton(
      paymentConfiguration:
          PaymentConfiguration.fromJsonString(paymentConfigurationJson),
      paymentItems: items,
      type: GooglePayButtonType.pay,
      onPaymentResult: onResult,
      onError: onError,
      loadingIndicator: const Center(child: CircularProgressIndicator()),
    );
  }
}

/// RevenueCat subscriptions: configure once, read entitlement.
abstract final class SukoonSubscriptions {
  static Future<void> configure(String apiKey) async {
    await Purchases.configure(PurchasesConfiguration(apiKey));
  }

  static Future<bool> hasEntitlement(String entitlementId) async {
    try {
      final info = await Purchases.getCustomerInfo();
      return info.entitlements.active.containsKey(entitlementId);
    } catch (_) {
      return false;
    }
  }

  static Future<SukoonResult<CustomerInfo>> purchase(
      Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return SukoonOk(result.customerInfo);
    } catch (_) {
      return const SukoonErr('تعذر إتمام الشراء، حاول تاني');
    }
  }

  static Future<SukoonResult<CustomerInfo>> restore() async {
    try {
      return SukoonOk(await Purchases.restorePurchases());
    } catch (_) {
      return const SukoonErr('تعذرت استعادة المشتريات');
    }
  }
}
