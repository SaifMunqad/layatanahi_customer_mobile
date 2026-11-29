import 'dart:async';

import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/models/cart_item.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';

/// Sums the total price across all [items] in the customer cart.
double calculateCheckoutSubtotal(List<CartItem> items) {
  var total = 0.0;
  for (final item in items) {
    total += item.totalPrice;
  }
  return total;
}

/// Formats a numeric currency amount with thousands separators.
String formatCheckoutAmount(double amount) {
  return amount
      .toStringAsFixed(0)
      .replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

/// Formats a countdown duration as `MM:SS`.
String formatCheckoutCountdown(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

/// Fetches the signed-in user's saved shipment addresses and updates
/// [AppController.shipmentAddresses].
///
/// Returns the resolved selected address ID preserving [currentSelectedId]
/// if still present, otherwise falling back to the default or first address.
Future<String?> refreshCheckoutShipmentAddresses(
  String? currentSelectedId,
) async {
  final controller = AppController.instance;
  if (!controller.isLoggedIn) {
    controller.replaceShipmentAddresses([]);
    return null;
  }
  final response = await ApiService.instance.get('/v1/customer/shipment-info');
  if (!response.isSuccess) {
    return controller.shipmentAddresses.isEmpty ? null : currentSelectedId;
  }

  List? rawList;
  if (response.data is List) {
    rawList = response.data as List;
  } else if (response.data is Map) {
    final d = response.data['data'];
    if (d is List) {
      rawList = d;
    } else if (d is Map && d['data'] is List) {
      rawList = d['data'] as List;
    } else if (response.data['shipment_info'] is List) {
      rawList = response.data['shipment_info'] as List;
    }
  }

  if (rawList is! List) {
    if (controller.shipmentAddresses.isNotEmpty && currentSelectedId == null) {
      final defaults = controller.shipmentAddresses.where((a) => a.isDefault);
      return defaults.isNotEmpty
          ? defaults.first.id
          : controller.shipmentAddresses.first.id;
    }
    return currentSelectedId;
  }

  final addresses = rawList
      .whereType<Map>()
      .map((item) => ShipmentAddress.fromApi(Map<String, dynamic>.from(item)))
      .toList();
  controller.replaceShipmentAddresses(addresses);

  if (addresses.any((address) => address.id == currentSelectedId)) {
    return currentSelectedId;
  }
  final defaults = addresses.where((address) => address.isDefault);
  return defaults.isNotEmpty ? defaults.first.id : addresses.firstOrNull?.id;
}

/// Result returned from [submitCheckoutOrder].
class CheckoutSubmissionResult {
  /// Whether the server accepted the checkout request.
  final bool success;

  /// Parsed checkout data payload when [success] is `true`.
  final Map<String, dynamic>? orderData;

  /// Created backend order identifier, if returned.
  final int? orderId;

  /// Created backend invoice identifier, if returned.
  final int? invoiceId;

  /// Payment gateway URL when HesabPay is selected.
  final String? paymentUrl;

  /// Expiry timestamp for temporary HesabPay payment links.
  final DateTime? paymentExpiresAt;

  /// Localized or server error message when [success] is `false`.
  final String? errorMessage;

  /// Creates a [CheckoutSubmissionResult].
  const CheckoutSubmissionResult({
    required this.success,
    this.orderData,
    this.orderId,
    this.invoiceId,
    this.paymentUrl,
    this.paymentExpiresAt,
    this.errorMessage,
  });
}

/// Submits `/v1/customer/checkout`, clears the cart on success, provisions a
/// HesabPay session when `paymentMethodId == 2`, and caches the new order.
Future<CheckoutSubmissionResult> submitCheckoutOrder({
  required List<CartItem> cartItems,
  required int addressId,
  required int paymentMethodId,
}) async {
  final stockIds = cartItems
      .map((e) => e.product.stockId ?? int.tryParse(e.product.id) ?? 1)
      .toList();
  final quantitiesMap = <String, int>{
    for (final item in cartItems)
      (item.product.stockId ?? int.tryParse(item.product.id) ?? 1).toString():
          item.quantity,
  };

  final body = {
    'shipment_info_id': addressId,
    'payment_method_id': paymentMethodId,
    'stock_ids': stockIds,
    'quantities': quantitiesMap,
  };

  final res = await ApiService.instance.post(
    '/v1/customer/checkout',
    body: body,
  );
  if (!res.isSuccess || res.data is! Map) {
    final errMsg =
        res.message ??
        (res.data is Map ? res.data['message']?.toString() : null) ??
        'Checkout failed';
    return CheckoutSubmissionResult(success: false, errorMessage: errMsg);
  }

  final data = Map<String, dynamic>.from(
    res.data['data'] as Map<String, dynamic>? ?? {},
  );
  AppController.instance.clearCart();

  final orderIds = (data['order_ids'] as List?)?.cast<dynamic>() ?? [];
  final invoiceIds = (data['invoice_ids'] as List?)?.cast<dynamic>() ?? [];
  final orderId = orderIds.isNotEmpty
      ? (int.tryParse(orderIds.first.toString()) ?? 1)
      : null;
  final invoiceId = invoiceIds.isNotEmpty
      ? (int.tryParse(invoiceIds.first.toString()) ?? 1)
      : null;
  var paymentUrl = data['payment_url']?.toString();

  final isHesabPay = paymentMethodId == 2;
  DateTime? expiresAt;
  if (isHesabPay) {
    if ((paymentUrl == null || paymentUrl.isEmpty) && invoiceId != null) {
      final sessionData = await PaymentService.instance.createHesabPaySession(
        invoiceId,
      );
      if (sessionData != null) {
        paymentUrl = sessionData['payment_url']?.toString();
      }
    }
    paymentUrl ??=
        'https://developers.hesab.com/checkout/demo-session?order=${orderId ?? 1}';
    expiresAt = DateTime.now().add(PaymentService.linkValidityDuration);
  }

  await AppDataManager.instance.saveOrUpdateOrder({
    'id':
        orderId?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
    'order_number':
        data['checkout_reference']?.toString() ??
        'CHK-${DateTime.now().millisecondsSinceEpoch}',
    'business_name': 'Layatanahi Store',
    'branch_name': 'Main Branch',
    'order_status': 'processing',
    'payment_status': 'unpaid',
    'payment_method': isHesabPay ? 'HesabPay' : 'Cash on Delivery (COD)',
    'payment_url': paymentUrl,
    'payment_expires_at': expiresAt?.toIso8601String(),
    'invoice_id': invoiceId?.toString(),
    'total_price':
        (data['grand_total'] ?? calculateCheckoutSubtotal(cartItems))
            .toString(),
    'order_date': DateTime.now().toIso8601String(),
    'items': cartItems
        .map(
          (c) => {
            'product_name': c.product.name,
            'quantity': c.quantity,
            'price': c.product.price,
            'total_price': c.totalPrice,
          },
        )
        .toList(),
  });

  data['payment_url'] = paymentUrl;
  data['payment_method_id'] = paymentMethodId;
  data['payment_status'] = 'unpaid';

  if (AppController.instance.isLoggedIn) {
    unawaited(AppDataManager.instance.fetchUserPayments(forceRefresh: true));
  }

  return CheckoutSubmissionResult(
    success: true,
    orderData: data,
    orderId: orderId,
    invoiceId: invoiceId,
    paymentUrl: paymentUrl,
    paymentExpiresAt: expiresAt,
  );
}

/// Requests a fresh HesabPay payment URL when an invoice payment link expires
/// and updates the cached order entry. Returns `null` if no renewal succeeded.
Future<({String url, DateTime expiresAt})?> renewExpiredHesabPaySession({
  required int invoiceId,
  required int? orderId,
}) async {
  final session = await PaymentService.instance.createHesabPaySession(invoiceId);
  final rawUrl = session?['payment_url']?.toString();
  if (rawUrl == null || rawUrl.isEmpty) {
    return null;
  }
  final expiresAt = DateTime.now().add(PaymentService.linkValidityDuration);
  await AppDataManager.instance.saveOrUpdateOrder({
    'id': orderId?.toString() ?? '',
    'payment_url': rawUrl,
    'payment_expires_at': expiresAt.toIso8601String(),
  });
  return (url: rawUrl, expiresAt: expiresAt);
}

/// Verifies whether the active order/invoice has been paid via [PaymentService].
///
/// Returns `true` if paid, `false` if unpaid, or `null` if verification fails.
Future<bool?> verifyCheckoutOrderPayment({
  required int? orderId,
  required int? invoiceId,
}) async {
  try {
    final res = await PaymentService.instance.checkOrderPaymentStatus(
      orderId: orderId ?? 0,
      invoiceId: invoiceId,
    );
    return res.isPaid;
  } catch (_) {
    return null;
  }
}
