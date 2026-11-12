import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Result of querying order or invoice payment status.
class PaymentVerificationResult {
  final bool isPaid;
  final String status;
  final double paidAmount;
  final double grandTotal;
  final double dueAmount;
  final String? orderNumber;
  final String? invoiceNumber;
  final String? paymentUrl;
  final DateTime? expiresAt;
  final String? message;

  const PaymentVerificationResult({
    required this.isPaid,
    required this.status,
    required this.paidAmount,
    required this.grandTotal,
    required this.dueAmount,
    this.orderNumber,
    this.invoiceNumber,
    this.paymentUrl,
    this.expiresAt,
    this.message,
  });

  factory PaymentVerificationResult.unpaid({
    String status = 'Pending',
    double paidAmount = 0.0,
    double grandTotal = 0.0,
    String? orderNumber,
    String? invoiceNumber,
    String? paymentUrl,
    DateTime? expiresAt,
    String? message,
  }) {
    return PaymentVerificationResult(
      isPaid: false,
      status: status,
      paidAmount: paidAmount,
      grandTotal: grandTotal,
      dueAmount: (grandTotal - paidAmount).clamp(0.0, double.infinity),
      orderNumber: orderNumber,
      invoiceNumber: invoiceNumber,
      paymentUrl: paymentUrl,
      expiresAt: expiresAt,
      message: message,
    );
  }

  factory PaymentVerificationResult.paid({
    double paidAmount = 0.0,
    double grandTotal = 0.0,
    String? orderNumber,
    String? invoiceNumber,
    String? message,
  }) {
    return PaymentVerificationResult(
      isPaid: true,
      status: 'Paid',
      paidAmount: paidAmount > 0 ? paidAmount : grandTotal,
      grandTotal: grandTotal,
      dueAmount: 0.0,
      orderNumber: orderNumber,
      invoiceNumber: invoiceNumber,
      message: message,
    );
  }
}

/// Service managing HesabPay checkout sessions, temporary payment link validity (30-minute limit),
/// and order payment verification with the backend server.
class PaymentService extends ChangeNotifier {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  /// Default expiration duration for temporary HesabPay checkout links (30 minutes).
  static const Duration linkValidityDuration = Duration(minutes: 30);

  bool _isVerifying = false;
  bool get isVerifying => _isVerifying;

  /// Creates a new HesabPay payment session for an invoice.
  /// Calls POST `/v1/customer/payments/hesabpay/session`.
  Future<Map<String, dynamic>?> createHesabPaySession(int invoiceId) async {
    try {
      final res = await ApiService.instance.post(
        '/v1/customer/payments/hesabpay/session',
        body: {'invoice_id': invoiceId},
      );

      if (res.isSuccess && res.data is Map) {
        final data = res.data['data'] as Map<String, dynamic>?;
        return data;
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error in createHesabPaySession: $e');
      }
      return null;
    }
  }

  /// Verifies with the backend whether the customer's order / invoice has been paid.
  /// Queries `/v1/customer/payments/{invoiceId}` and/or `/v1/customer/orders/{orderId}`.
  Future<PaymentVerificationResult> checkOrderPaymentStatus({
    required int orderId,
    int? invoiceId,
  }) async {
    _isVerifying = true;
    notifyListeners();

    try {
      // 1. Try checking invoice payment endpoint first if invoiceId is available
      if (invoiceId != null && invoiceId > 0) {
        final payRes = await ApiService.instance.get('/v1/customer/payments/$invoiceId');
        if (payRes.isSuccess && payRes.data is Map) {
          final data = payRes.data['data'] as Map<String, dynamic>? ?? {};
          final bool isPaid = data['is_paid'] == true ||
              (data['status']?.toString().toLowerCase() == 'completed' ||
                  data['status']?.toString().toLowerCase() == 'paid');
          final double paidAmt = (data['paid_amount'] as num?)?.toDouble() ?? 0.0;
          final double grandTot = (data['grand_total'] as num?)?.toDouble() ??
              (data['amount'] as num?)?.toDouble() ?? 0.0;
          final statusStr = data['status']?.toString() ?? (isPaid ? 'Paid' : 'Pending');
          final orderObj = data['order'] as Map<String, dynamic>?;
          final orderNum = orderObj?['order_number']?.toString();
          final invObj = data['invoice'] as Map<String, dynamic>?;
          final invNum = invObj?['invoice_number']?.toString();

          // Sync with local AppDataManager
          await AppDataManager.instance.updateOrderPaymentStatus(
            orderId: orderId,
            isPaid: isPaid,
            statusText: isPaid ? 'paid' : 'unpaid',
          );

          _isVerifying = false;
          notifyListeners();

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
      }

      // 2. Fallback to order details endpoint: /v1/customer/orders/{orderId}
      final orderRes = await ApiService.instance.get('/v1/customer/orders/$orderId');
      if (orderRes.isSuccess && orderRes.data is Map) {
        final data = orderRes.data['data'] as Map<String, dynamic>? ?? {};
        final invoice = data['invoice'] as Map<String, dynamic>? ?? {};
        final double paidAmt = double.tryParse(invoice['paid_amount']?.toString() ?? '0') ?? 0.0;
        final double grandTot = double.tryParse(invoice['grand_total']?.toString() ?? '0') ?? 0.0;
        final bool isPaid = (paidAmt >= grandTot && grandTot > 0) ||
            data['status']?.toString().toLowerCase() == 'completed' ||
            invoice['payment_status_id'] == 2; // 2 usually represents Paid in DB
        final orderNum = data['order_number']?.toString();
        final invNum = invoice['invoice_number']?.toString();

        await AppDataManager.instance.updateOrderPaymentStatus(
          orderId: orderId,
          isPaid: isPaid,
          statusText: isPaid ? 'paid' : 'unpaid',
        );

        _isVerifying = false;
        notifyListeners();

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

      _isVerifying = false;
      notifyListeners();
      return PaymentVerificationResult.unpaid(message: 'Could not retrieve payment status');
    } catch (e) {
      if (kDebugMode) {
        print('Error verifying order payment status: $e');
      }
      _isVerifying = false;
      notifyListeners();
      return PaymentVerificationResult.unpaid(message: e.toString());
    }
  }

  /// Verifies a specific HesabPay gateway session id via POST `/v1/customer/payments/hesabpay/verify`.
  Future<bool> verifyHesabPaySession(String sessionId) async {
    try {
      final res = await ApiService.instance.post(
        '/v1/customer/payments/hesabpay/verify',
        body: {'session_id': sessionId},
      );
      if (res.isSuccess && res.data is Map) {
        final d = res.data['data'] as Map<String, dynamic>? ?? {};
        return d['success'] == true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Calculates remaining time before the 30-minute payment link expires.
  Duration getRemainingExpiryTime(DateTime? expiresAt) {
    if (expiresAt == null) return Duration.zero;
    final now = DateTime.now();
    if (now.isAfter(expiresAt)) return Duration.zero;
    return expiresAt.difference(now);
  }

  /// Checks if the temporary payment link has exceeded its 30-minute validity.
  bool isLinkExpired(DateTime? expiresAt) {
    if (expiresAt == null) return true;
    return DateTime.now().isAfter(expiresAt);
  }

  /// Formats duration as mm:ss (e.g. 28:45).
  String formatCountdown(Duration duration) {
    if (duration <= Duration.zero) return '00:00';
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
