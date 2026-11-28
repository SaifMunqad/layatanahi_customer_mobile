import 'dart:math' as math;

import 'package:layatanahi_mobile/services/api_service.dart';

/// Normalizes a customer payment / invoice JSON map from `/v1/customer/payments`
/// into a unified structure for `MyPaymentsPage` and SQLite caching.
Map<String, dynamic> normalizePaymentMap(Map<String, dynamic> p) {
  final inv = p['invoice'] is Map
      ? Map<String, dynamic>.from(p['invoice'] as Map)
      : <String, dynamic>{};
  final ord = p['order'] is Map
      ? Map<String, dynamic>.from(p['order'] as Map)
      : <String, dynamic>{};

  final idStr = p['id']?.toString() ?? '';
  final invoiceIdStr =
      inv['id']?.toString() ??
      p['invoice_id']?.toString() ??
      (p['invoice_number'] != null ? idStr : null);
  final orderIdStr = ord['id']?.toString() ?? p['order_id']?.toString();

  final invoiceNumber =
      p['invoice_number']?.toString() ??
      inv['invoice_number']?.toString() ??
      p['number']?.toString();
  final orderNumber =
      p['order_number']?.toString() ??
      ord['order_number']?.toString() ??
      (orderIdStr != null && orderIdStr.isNotEmpty
          ? '#ORD-$orderIdStr'
          : (invoiceNumber ?? '#PAY-${idStr.isNotEmpty ? idStr : 'N/A'}'));
  final transactionId =
      p['transaction_id']?.toString() ??
      p['reference']?.toString() ??
      p['payment_reference']?.toString() ??
      p['receipt_number']?.toString() ??
      invoiceNumber ??
      'TXN-${idStr.isNotEmpty ? idStr : orderNumber.replaceAll('#', '')}';

  final grandTot =
      double.tryParse(p['grand_total']?.toString() ?? '') ??
      double.tryParse(inv['grand_total']?.toString() ?? '') ??
      double.tryParse(p['amount']?.toString() ?? '') ??
      double.tryParse(p['total_amount']?.toString() ?? '') ??
      double.tryParse(p['total']?.toString() ?? '') ??
      0.0;
  final paidAmt =
      double.tryParse(p['paid_amount']?.toString() ?? '') ??
      double.tryParse(p['amount_paid']?.toString() ?? '') ??
      double.tryParse(inv['paid_amount']?.toString() ?? '') ??
      0.0;
  final dueAmt =
      double.tryParse(p['due_amount']?.toString() ?? '') ??
      double.tryParse(p['balance_due']?.toString() ?? '') ??
      math.max(0.0, grandTot - paidAmt);

  final rawStatus = (p['payment_status'] ??
          p['status'] ??
          inv['payment_status'] ??
          '')
      .toString()
      .toLowerCase();
  final isPaid =
      p['is_paid'] == true ||
      p['is_paid'] == 1 ||
      inv['payment_status_id'] == 2 ||
      rawStatus == 'paid' ||
      rawStatus == 'completed' ||
      rawStatus == 'successful' ||
      rawStatus == 'success' ||
      (grandTot > 0 && paidAmt >= grandTot && dueAmt <= 0);

  final String normalizedStatus;
  if (isPaid) {
    normalizedStatus = 'paid';
  } else if (rawStatus == 'refunded') {
    normalizedStatus = 'refunded';
  } else if (rawStatus == 'failed') {
    normalizedStatus = 'failed';
  } else if (rawStatus == 'partially_paid' ||
      rawStatus == 'partial' ||
      (paidAmt > 0 && paidAmt < grandTot)) {
    normalizedStatus = 'partially_paid';
  } else {
    normalizedStatus = 'pending';
  }

  final payMethod = p['payment_method'] is Map
      ? (p['payment_method']['name']?.toString() ?? 'HesabPay')
      : (p['payment_method']?.toString() ??
          p['method']?.toString() ??
          'HesabPay');

  final businessName =
      p['business_name']?.toString() ??
      (p['business'] is Map ? p['business']['name']?.toString() : null) ??
      (p['seller'] is Map ? p['seller']['name']?.toString() : null) ??
      ord['business_name']?.toString() ??
      (inv['issuing_source'] is Map
          ? (inv['issuing_source']['name']?.toString() ??
              inv['issuing_source']['code']?.toString())
          : null) ??
      'Layatanahi Store';
  final branchName =
      p['branch_name']?.toString() ??
      (p['branch'] is Map ? p['branch']['name']?.toString() : null) ??
      ord['branch_name']?.toString() ??
      'Main Branch';

  final rawAvatar =
      p['business_avatar_url']?.toString() ??
      (p['business'] is Map
          ? (p['business']['logo']?.toString() ??
              p['business']['avatar']?.toString())
          : null);
  final businessAvatarUrl = rawAvatar != null && rawAvatar.trim().isNotEmpty
      ? ApiConfig.resolvePublicUrl(rawAvatar)
      : null;

  final rawItems =
      p['items'] ??
      inv['purchase_products'] ??
      ord['items'] ??
      p['purchase_products'];
  final description = _buildPaymentDescription(
    p: p,
    rawItems: rawItems,
    invoiceNumber: invoiceNumber,
  );

  final date =
      p['paid_at']?.toString() ??
      p['payment_date']?.toString() ??
      p['created_at']?.toString() ??
      p['date']?.toString() ??
      DateTime.now().toIso8601String();

  final rawCanPay = p['can_pay'] ?? inv['can_pay'];
  final canPayFlag = rawCanPay is bool
      ? rawCanPay
      : (rawCanPay == 1 ? true : (rawCanPay == 0 ? false : null));

  final hesSession = p['hesabpay_session'] is Map
      ? Map<String, dynamic>.from(p['hesabpay_session'] as Map)
      : <String, dynamic>{};
  final paymentUrl =
      (p['payment_url'] ?? inv['payment_url'] ?? hesSession['payment_url'])
          ?.toString();
  final paymentExpiresAt =
      (p['payment_expires_at'] ??
              p['expires_at'] ??
              p['link_expires_at'] ??
              p['valid_until'] ??
              inv['payment_expires_at'] ??
              inv['expires_at'] ??
              hesSession['expires_at'] ??
              hesSession['payment_expires_at'])
          ?.toString();
  final sessionId =
      (p['session_id'] ?? inv['session_id'] ?? hesSession['session_id'])
          ?.toString();
  final orderMissing =
      p['order_deleted'] == true ||
      p['is_order_deleted'] == true ||
      (p.containsKey('order') &&
          p['order'] == null &&
          (orderIdStr == null || orderIdStr.isEmpty));
  final isExplicitlyExpired =
      rawStatus == 'expired' || p['is_expired'] == true;

  return {
    'id': idStr,
    'transaction_id': transactionId,
    if (invoiceIdStr != null && invoiceIdStr.isNotEmpty)
      'invoice_id': invoiceIdStr,
    if (invoiceNumber != null && invoiceNumber.isNotEmpty)
      'invoice_number': invoiceNumber,
    if (orderIdStr != null && orderIdStr.isNotEmpty) 'order_id': orderIdStr,
    'order_number': orderNumber,
    'business_name': businessName,
    'branch_name': branchName,
    'business_avatar_url': ?businessAvatarUrl,
    'amount': grandTot > 0 ? grandTot : paidAmt,
    'grand_total': grandTot,
    'paid_amount': paidAmt,
    'due_amount': dueAmt,
    'payment_status': normalizedStatus,
    'status': normalizedStatus,
    'payment_method': payMethod,
    'purchase_description': description,
    'receipt_number':
        p['receipt_number']?.toString() ??
        invoiceNumber ??
        'RCP-${invoiceIdStr ?? idStr}',
    'date': date,
    'can_pay': ?canPayFlag,
    if (paymentUrl != null && paymentUrl.isNotEmpty) 'payment_url': paymentUrl,
    if (paymentExpiresAt != null && paymentExpiresAt.isNotEmpty)
      'payment_expires_at': paymentExpiresAt,
    if (sessionId != null && sessionId.isNotEmpty) 'session_id': sessionId,
    if (orderMissing) 'order_missing': true,
    if (isExplicitlyExpired) 'is_expired': true,
    'items': ?rawItems,
    if (p['payments'] != null) 'payments': p['payments'],
  };
}

String _buildPaymentDescription({
  required Map<String, dynamic> p,
  required dynamic rawItems,
  required String? invoiceNumber,
}) {
  var description =
      p['purchase_description']?.toString() ?? p['description']?.toString() ?? '';
  if (description.trim().isEmpty && rawItems is List && rawItems.isNotEmpty) {
    final titles = rawItems
        .map(
          (it) => it is Map
              ? (it['product_name'] ??
                  it['title'] ??
                  it['name'] ??
                  (it['product'] is Map ? it['product']['name'] : null))
              : it.toString(),
        )
        .where((t) => t != null && t.toString().trim().isNotEmpty)
        .toList();
    if (titles.isNotEmpty) {
      description = titles.take(2).join(', ');
      if (titles.length > 2) {
        description += ' +${titles.length - 2}';
      }
    }
  }
  if (description.trim().isEmpty) {
    description = invoiceNumber != null ? 'Invoice $invoiceNumber' : 'Order Payment';
  }
  return description;
}

/// Returns `true` when an unpaid timed payment record [p] has expired.
bool isPaymentExpiredRecord(Map<String, dynamic> p) {
  final status = (p['payment_status'] ?? p['status'] ?? '')
      .toString()
      .toLowerCase()
      .trim();
  if (status == 'paid' ||
      status == 'completed' ||
      status == 'successful' ||
      status == 'success' ||
      status == 'refunded') {
    return false;
  }
  if (p['is_expired'] == true || status == 'expired') {
    return true;
  }
  final rawExp = p['payment_expires_at'] ?? p['expires_at'];
  if (rawExp != null && rawExp.toString().trim().isNotEmpty) {
    final exp = DateTime.tryParse(rawExp.toString());
    if (exp != null && DateTime.now().isAfter(exp)) {
      return true;
    }
    return false;
  }
  final method = (p['payment_method'] ?? '').toString().toLowerCase();
  final hasUrl = p['payment_url']?.toString().trim().isNotEmpty ?? false;
  if (method.contains('hesabpay') && hasUrl) {
    final rawDate = p['date'] ?? p['created_at'];
    if (rawDate != null) {
      final parsed = DateTime.tryParse(rawDate.toString());
      if (parsed != null &&
          DateTime.now().isAfter(parsed.add(const Duration(minutes: 30)))) {
        return true;
      }
    }
  }
  return false;
}

/// Returns `true` when [payment] corresponds to any order present in [orders].
bool doesPaymentMatchOrderList(
  Map<String, dynamic> payment,
  List<Map<String, dynamic>> orders,
) {
  if (orders.isEmpty) {
    return false;
  }
  final pOrderId = payment['order_id']?.toString().trim() ?? '';
  final pOrderNum =
      payment['order_number']?.toString().trim().toLowerCase() ?? '';
  final pInvoiceId = payment['invoice_id']?.toString().trim() ?? '';
  final pInvoiceNum =
      payment['invoice_number']?.toString().trim().toLowerCase() ?? '';

  for (final o in orders) {
    final oId = o['id']?.toString().trim() ?? '';
    final oNum = o['order_number']?.toString().trim().toLowerCase() ?? '';
    final oInvId = o['invoice_id']?.toString().trim() ?? '';
    final oInvNum = o['invoice_number']?.toString().trim().toLowerCase() ?? '';

    if (pOrderId.isNotEmpty && oId.isNotEmpty && pOrderId == oId) {
      return true;
    }
    if (pOrderNum.isNotEmpty && oNum.isNotEmpty && pOrderNum == oNum) {
      return true;
    }
    if (pInvoiceId.isNotEmpty && oInvId.isNotEmpty && pInvoiceId == oInvId) {
      return true;
    }
    if (pInvoiceNum.isNotEmpty && oInvNum.isNotEmpty && pInvoiceNum == oInvNum) {
      return true;
    }
  }
  return false;
}
