import 'package:layatanahi_mobile/services/payment/payment_verification_result.dart';

/// Extracts a [PaymentVerificationResult] from `GET /v1/customer/payments/{invoiceId}`.
PaymentVerificationResult parsePaymentEndpointVerification(Map payData) {
  final data = payData['data'] as Map<String, dynamic>? ?? {};
  final invObj = data['invoice'] is Map
      ? Map<String, dynamic>.from(data['invoice'] as Map)
      : null;
  final orderObj = data['order'] is Map
      ? Map<String, dynamic>.from(data['order'] as Map)
      : null;

  final rawStatus =
      (data['payment_status'] ??
              data['status'] ??
              invObj?['payment_status'] ??
              '')
          .toString()
          .toLowerCase();
  final paidAmt =
      double.tryParse(
        (data['paid_amount'] ??
                data['amount_paid'] ??
                invObj?['paid_amount'] ??
                0)
            .toString(),
      ) ??
      0.0;
  final grandTot =
      double.tryParse(
        (data['grand_total'] ?? data['amount'] ?? invObj?['grand_total'] ?? 0)
            .toString(),
      ) ??
      0.0;

  final isPaid =
      data['is_paid'] == true ||
      rawStatus == 'completed' ||
      rawStatus == 'paid' ||
      rawStatus == 'success' ||
      rawStatus == 'successful' ||
      invObj?['payment_status_id'] == 2 ||
      (grandTot > 0 && paidAmt >= grandTot);

  final statusStr =
      (data['payment_status'] ?? data['status'])?.toString() ??
      (isPaid ? 'Paid' : 'Pending');
  final orderNum = orderObj?['order_number']?.toString();
  final invNum =
      (invObj?['invoice_number'] ?? data['invoice_number'])?.toString();

  return PaymentVerificationResult(
    isPaid: isPaid,
    status: statusStr,
    paidAmount: paidAmt,
    grandTotal: grandTot,
    dueAmount: (grandTot - paidAmt).clamp(0.0, double.infinity),
    orderNumber: orderNum,
    invoiceNumber: invNum,
  );
}

/// Extracts a [PaymentVerificationResult] from `GET /v1/customer/orders/{orderId}`.
PaymentVerificationResult parseOrderEndpointVerification(Map orderData) {
  final data = orderData['data'] as Map<String, dynamic>? ?? {};
  final invoice = data['invoice'] as Map<String, dynamic>? ?? {};
  final paidAmt =
      double.tryParse(
        (invoice['paid_amount'] ?? data['paid_amount'] ?? '0').toString(),
      ) ??
      0.0;
  final grandTot =
      double.tryParse(
        (invoice['grand_total'] ?? data['grand_total'] ?? data['total'] ?? '0')
            .toString(),
      ) ??
      0.0;
  final payStatus =
      (data['payment_status'] ?? invoice['payment_status'] ?? '')
          .toString()
          .toLowerCase();
  final isPaid =
      (paidAmt >= grandTot && grandTot > 0) ||
      payStatus == 'paid' ||
      payStatus == 'completed' ||
      data['status']?.toString().toLowerCase() == 'completed' ||
      invoice['payment_status_id'] == 2;
  final orderNum = data['order_number']?.toString();
  final invNum = invoice['invoice_number']?.toString();

  return PaymentVerificationResult(
    isPaid: isPaid,
    status: isPaid ? 'Paid' : 'Pending',
    paidAmount: paidAmt,
    grandTotal: grandTot,
    dueAmount: (grandTot - paidAmt).clamp(0.0, double.infinity),
    orderNumber: orderNum,
    invoiceNumber: invNum,
  );
}
