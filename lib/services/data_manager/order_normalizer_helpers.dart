/// Extracts payment method display string from an order [m] or its nested
/// invoice [inv].
String extractOrderPaymentMethod(
  Map<String, dynamic> m,
  Map<String, dynamic> inv,
) {
  if (inv['payments'] is List && (inv['payments'] as List).isNotEmpty) {
    final firstPay = inv['payments'][0];
    if (firstPay is Map) {
      return firstPay['payment_method'] is Map
          ? (firstPay['payment_method']['name']?.toString() ?? 'HesabPay')
          : (firstPay['payment_method']?.toString() ??
              firstPay['method']?.toString() ??
              'HesabPay');
    }
  }
  if (m['payments'] is List && (m['payments'] as List).isNotEmpty) {
    final firstPay = m['payments'][0];
    if (firstPay is Map) {
      return firstPay['payment_method'] is Map
          ? (firstPay['payment_method']['name']?.toString() ?? 'HesabPay')
          : (firstPay['payment_method']?.toString() ??
              firstPay['method']?.toString() ??
              'HesabPay');
    }
  }
  if (m['payment_method'] != null) {
    return m['payment_method'] is Map
        ? (m['payment_method']['name']?.toString() ?? 'HesabPay')
        : m['payment_method'].toString();
  }
  if (inv['notes']?.toString().contains('CHK-') == true) {
    return 'HesabPay';
  }
  return 'Standard Payment';
}

/// Resolves normalized lowercase order payment status (`paid`,
/// `partially_paid`, `refunded`, `failed`, `pending`, or `unpaid`).
String resolveNormalizedPaymentStatus({
  required bool isPaid,
  required String payStatusRaw,
  required double paidAmt,
  required double grandTot,
}) {
  if (isPaid) {
    return 'paid';
  }
  if (payStatusRaw == 'partially_paid' ||
      payStatusRaw == 'partial' ||
      (paidAmt > 0 && paidAmt < grandTot)) {
    return 'partially_paid';
  }
  if (payStatusRaw == 'refunded') {
    return 'refunded';
  }
  if (payStatusRaw == 'failed') {
    return 'failed';
  }
  if (payStatusRaw == 'pending') {
    return 'pending';
  }
  return 'unpaid';
}

/// Extracts the active/unpaid payment session map attached to [m] or [inv].
Map<String, dynamic> extractActivePaymentMap(
  Map<String, dynamic> m,
  Map<String, dynamic> inv,
) {
  final direct = m['latest_payment'] is Map
      ? Map<String, dynamic>.from(m['latest_payment'] as Map)
      : (m['active_payment'] is Map
          ? Map<String, dynamic>.from(m['active_payment'] as Map)
          : (m['payment'] is Map
              ? Map<String, dynamic>.from(m['payment'] as Map)
              : (m['hesabpay_session'] is Map
                  ? Map<String, dynamic>.from(m['hesabpay_session'] as Map)
                  : <String, dynamic>{})));
  if (direct.isNotEmpty) {
    return direct;
  }
  final rawPaymentsList = m['payments'] ?? inv['payments'];
  if (rawPaymentsList is List) {
    for (final entry in rawPaymentsList.whereType<Map>()) {
      final eStatus = (entry['status'] ?? entry['payment_status'] ?? '')
          .toString()
          .toLowerCase();
      if (eStatus != 'paid' &&
          eStatus != 'completed' &&
          eStatus != 'expired' &&
          entry['payment_url'] != null) {
        return Map<String, dynamic>.from(entry);
      }
    }
  }
  return <String, dynamic>{};
}

/// Parses a dynamic boolean or `0`/`1` flag to a nullable [bool].
bool? parseNullableFlag(dynamic raw) {
  if (raw is bool) {
    return raw;
  }
  if (raw == 1) {
    return true;
  }
  if (raw == 0) {
    return false;
  }
  return null;
}
