import 'dart:math' as math;

import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/data_manager/order_normalizer_helpers.dart';

int? _asInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  if (value == null) {
    return null;
  }
  return int.tryParse(value.toString());
}

/// Extracts a readable single-line address string from a raw API address
/// string or nested address map.
String extractAddressString(dynamic val) {
  if (val == null) {
    return '';
  }
  if (val is String && val.trim().isNotEmpty) {
    return val.trim();
  }
  if (val is Map) {
    final street =
        val['address_one'] ?? val['street_address'] ?? val['address'] ?? '';
    final district = val['district'] ?? '';
    final rawCityObj = val['customerCity'] ?? val['customer_city'];
    final nestedCity = rawCityObj is Map
        ? (rawCityObj['name'] ?? rawCityObj['city_name'])
        : null;
    final city = val['city'] ?? nestedCity ?? val['province'] ?? '';
    final parts = [street, district, city]
        .where((s) => s != null && s.toString().trim().isNotEmpty)
        .map((s) => s.toString().trim())
        .toList();
    if (parts.isNotEmpty) {
      return parts.join(', ');
    }
  }
  return '';
}

/// Normalizes a raw customer order JSON payload from the backend into a
/// consistent flat map consumed by `MyOrdersPage`, `CheckoutPage`, and SQLite.
Map<String, dynamic> normalizeOrderMap(Map<String, dynamic> m) {
  final inv = m['invoice'] is Map
      ? Map<String, dynamic>.from(m['invoice'] as Map)
      : <String, dynamic>{};
  final delivery = m['delivery'] is Map
      ? Map<String, dynamic>.from(m['delivery'] as Map)
      : (m['tracking'] is Map
          ? Map<String, dynamic>.from(m['tracking'] as Map)
          : (m['shipment'] is Map
              ? Map<String, dynamic>.from(m['shipment'] as Map)
              : <String, dynamic>{}));

  final payMethod = extractOrderPaymentMethod(m, inv);

  final grandTot =
      double.tryParse(inv['grand_total']?.toString() ?? '') ??
      double.tryParse(inv['total']?.toString() ?? '') ??
      double.tryParse(m['grand_total']?.toString() ?? '') ??
      double.tryParse(m['total_price']?.toString() ?? '') ??
      double.tryParse(m['total']?.toString() ?? '') ??
      double.tryParse(m['total_amount']?.toString() ?? '') ??
      double.tryParse(m['amount']?.toString() ?? '') ??
      0.0;
  final paidAmt =
      double.tryParse(inv['paid_amount']?.toString() ?? '') ??
      double.tryParse(m['paid_amount']?.toString() ?? '') ??
      double.tryParse(m['amount_paid']?.toString() ?? '') ??
      0.0;
  final dueAmt =
      double.tryParse(inv['due_amount']?.toString() ?? '') ??
      double.tryParse(m['due_amount']?.toString() ?? '') ??
      math.max(0.0, grandTot - paidAmt);

  final payStatusRaw = (m['payment_status'] ??
          inv['payment_status'] ??
          (inv['payment_status'] is Map
              ? inv['payment_status']['code']
              : null) ??
          '')
      .toString()
      .toLowerCase();
  final isPaid =
      (paidAmt >= grandTot && grandTot > 0) ||
      inv['payment_status_id'] == 2 ||
      payStatusRaw == 'paid' ||
      payStatusRaw == 'completed' ||
      payStatusRaw == 'successful' ||
      payStatusRaw == 'success' ||
      m['is_paid'] == true ||
      m['is_paid'] == 1;

  final normalizedPayStatus = resolveNormalizedPaymentStatus(
    isPaid: isPaid,
    payStatusRaw: payStatusRaw,
    paidAmt: paidAmt,
    grandTot: grandTot,
  );

  final orderStatus =
      (m['order_status'] ?? m['status'] ?? m['state'] ?? 'processing')
          .toString();

  final businessName =
      m['business_name']?.toString() ??
      (m['business'] is Map ? m['business']['name']?.toString() : null) ??
      (m['seller'] is Map ? m['seller']['name']?.toString() : null) ??
      m['seller_name']?.toString() ??
      (inv['issuing_source'] is Map
          ? (inv['issuing_source']['name']?.toString() ??
              inv['issuing_source']['code']?.toString())
          : null) ??
      'Layatanahi Merchant';
  final branchName =
      m['branch_name']?.toString() ??
      (m['branch'] is Map ? m['branch']['name']?.toString() : null) ??
      (m['seller_branch'] is Map
          ? m['seller_branch']['name']?.toString()
          : null) ??
      'Main Branch';

  final orderNum =
      m['order_number']?.toString() ??
      m['order_no']?.toString() ??
      m['code']?.toString() ??
      '#ORD-${m['id'] ?? 'N/A'}';
  final orderId = m['id']?.toString() ?? '';
  final invoiceId = inv['id']?.toString() ?? m['invoice_id']?.toString();
  final invoiceNumber =
      inv['invoice_number']?.toString() ??
      m['invoice_number']?.toString() ??
      inv['number']?.toString();
  final orderDate =
      m['order_date']?.toString() ??
      m['created_at']?.toString() ??
      m['date']?.toString() ??
      DateTime.now().toIso8601String();

  final activePayMap = extractActivePaymentMap(m, inv);
  var paymentUrl =
      (m['payment_url'] ?? inv['payment_url'] ?? activePayMap['payment_url'])
          ?.toString();
  var paymentExpiresAt =
      (m['payment_expires_at'] ??
              m['expires_at'] ??
              m['link_expires_at'] ??
              m['valid_until'] ??
              inv['payment_expires_at'] ??
              inv['expires_at'] ??
              activePayMap['payment_expires_at'] ??
              activePayMap['expires_at'] ??
              activePayMap['valid_until'])
          ?.toString();
  var sessionId =
      (m['session_id'] ?? inv['session_id'] ?? activePayMap['session_id'])
          ?.toString();

  if (!isPaid &&
      paymentExpiresAt != null &&
      paymentExpiresAt.trim().isNotEmpty) {
    final exp = DateTime.tryParse(paymentExpiresAt);
    if (exp != null && DateTime.now().isAfter(exp)) {
      paymentUrl = null;
      paymentExpiresAt = null;
      sessionId = null;
    }
  }

  final rawAvatar =
      m['business_avatar_url']?.toString() ??
      (m['business'] is Map
          ? (m['business']['logo']?.toString() ??
              m['business']['avatar']?.toString())
          : null) ??
      (m['seller'] is Map ? m['seller']['logo']?.toString() : null);
  final businessAvatarUrl = rawAvatar != null && rawAvatar.trim().isNotEmpty
      ? ApiConfig.resolvePublicUrl(rawAvatar)
      : null;

  final items =
      m['items'] ??
      inv['purchase_products'] ??
      m['order_items'] ??
      m['products'] ??
      const [];
  final itemCount =
      _asInt(m['item_count'] ?? m['items_count']) ??
      (items is List ? items.length : 0);

  final rawAddr =
      m['delivery_address'] ??
      m['shipping_address'] ??
      m['shipment_info'] ??
      inv['delivery_address'] ??
      inv['shipment_info'];
  final deliveryAddress = extractAddressString(rawAddr);

  final trackingNumber =
      m['tracking_number']?.toString() ??
      delivery['tracking_number']?.toString() ??
      delivery['tracking_code']?.toString();
  final shipmentMethod =
      m['shipment_method']?.toString() ??
      m['delivery_method']?.toString() ??
      (m['shipping_method'] is Map
          ? m['shipping_method']['name']?.toString()
          : m['shipping_method']?.toString()) ??
      delivery['shipment_method']?.toString() ??
      delivery['method']?.toString() ??
      delivery['carrier']?.toString();
  final deliveryState =
      m['delivery_state']?.toString() ??
      m['delivery_status']?.toString() ??
      delivery['state']?.toString() ??
      delivery['status']?.toString() ??
      delivery['current_state']?.toString() ??
      orderStatus;
  final deliveryPosition =
      m['delivery_position']?.toString() ??
      delivery['position']?.toString() ??
      delivery['current_position']?.toString() ??
      delivery['current_location']?.toString() ??
      delivery['location']?.toString();
  final trackingTimeline =
      m['timeline'] ??
      delivery['timeline'] ??
      delivery['history'] ??
      delivery['events'] ??
      m['tracking_history'];

  final canPayFlag = parseNullableFlag(m['can_pay'] ?? inv['can_pay']);
  final canCancelFlag = parseNullableFlag(m['can_cancel']);

  return {
    'id': orderId,
    'order_number': orderNum,
    'invoice_id': invoiceId,
    if (invoiceNumber != null && invoiceNumber.isNotEmpty)
      'invoice_number': invoiceNumber,
    'business_name': businessName,
    'branch_name': branchName,
    'business_avatar_url': ?businessAvatarUrl,
    'order_status': orderStatus,
    'payment_status': normalizedPayStatus,
    'payment_method': payMethod,
    'total_price': grandTot.toString(),
    'grand_total': grandTot,
    'paid_amount': paidAmt,
    'due_amount': dueAmt,
    'order_date': orderDate,
    if (paymentUrl != null && paymentUrl.isNotEmpty) 'payment_url': paymentUrl,
    if (paymentExpiresAt != null && paymentExpiresAt.isNotEmpty)
      'payment_expires_at': paymentExpiresAt,
    if (sessionId != null && sessionId.isNotEmpty) 'session_id': sessionId,
    'can_pay': ?canPayFlag,
    'can_cancel': ?canCancelFlag,
    if (trackingNumber != null && trackingNumber.isNotEmpty)
      'tracking_number': trackingNumber,
    if (shipmentMethod != null && shipmentMethod.isNotEmpty)
      'shipment_method': shipmentMethod,
    'delivery_state': deliveryState,
    if (deliveryPosition != null && deliveryPosition.isNotEmpty)
      'delivery_position': deliveryPosition,
    'tracking_timeline': ?trackingTimeline,
    'item_count': itemCount,
    'items': items,
    if (m['payments'] != null || inv['payments'] != null)
      'payments': m['payments'] ?? inv['payments'],
    if (inv.isNotEmpty) 'invoice': inv,
    if (delivery.isNotEmpty) 'delivery': delivery,
    'delivery_address': deliveryAddress.isNotEmpty
        ? deliveryAddress
        : 'Kabul, Afghanistan',
  };
}
