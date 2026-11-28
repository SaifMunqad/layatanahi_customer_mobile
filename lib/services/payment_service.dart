import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/payment/payment_status_mapper.dart';
import 'package:layatanahi_mobile/services/payment/payment_verification_result.dart';

export 'package:layatanahi_mobile/services/payment/payment_verification_result.dart';

/// Service managing HesabPay checkout sessions, temporary payment link validity
/// (30-minute limit), and order payment verification with the backend server.
class PaymentService extends ChangeNotifier {
  PaymentService._();

  /// Shared singleton payment verification & gateway service.
  static final PaymentService instance = PaymentService._();

  /// Default expiration duration for temporary HesabPay checkout links (30 minutes).
  static const Duration linkValidityDuration = Duration(minutes: 30);

  /// Default deep-link success callback URI for HesabPay mobile sessions.
  static const String defaultRedirectSuccessUrl =
      'layatanahi://payment/success';

  /// Default deep-link failure callback URI for HesabPay mobile sessions.
  static const String defaultRedirectFailureUrl =
      'layatanahi://payment/failure';

  bool _isVerifying = false;

  /// Whether a payment status verification request is currently in flight.
  bool get isVerifying => _isVerifying;

  /// Creates a new HesabPay payment session for [invoiceId].
  ///
  /// Calls `POST /v1/customer/payments/hesabpay/session`.
  Future<Map<String, dynamic>?> createHesabPaySession(
    int invoiceId, {
    String? redirectSuccessUrl = defaultRedirectSuccessUrl,
    String? redirectFailureUrl = defaultRedirectFailureUrl,
  }) async {
    final result = await createHesabPaySessionDetailed(
      invoiceId,
      redirectSuccessUrl: redirectSuccessUrl,
      redirectFailureUrl: redirectFailureUrl,
    );
    return result.data;
  }

  /// Detailed variant of [createHesabPaySession] returning status code and message.
  Future<({Map<String, dynamic>? data, int statusCode, String? message})>
  createHesabPaySessionDetailed(
    int invoiceId, {
    String? redirectSuccessUrl = defaultRedirectSuccessUrl,
    String? redirectFailureUrl = defaultRedirectFailureUrl,
  }) async {
    try {
      final body = <String, dynamic>{
        'invoice_id': invoiceId,
        if (redirectSuccessUrl != null && redirectSuccessUrl.trim().isNotEmpty)
          'redirect_success_url': redirectSuccessUrl.trim(),
        if (redirectFailureUrl != null && redirectFailureUrl.trim().isNotEmpty)
          'redirect_failure_url': redirectFailureUrl.trim(),
      };

      final res = await ApiService.instance.post(
        '/v1/customer/payments/hesabpay/session',
        body: body,
      );

      if (res.isSuccess && res.data is Map) {
        final raw = Map<String, dynamic>.from(res.data as Map);
        final data = raw['data'] is Map
            ? Map<String, dynamic>.from(raw['data'] as Map)
            : raw;
        return (data: data, statusCode: res.statusCode, message: res.message);
      }
      return (data: null, statusCode: res.statusCode, message: res.message);
    } catch (e) {
      if (kDebugMode) {
        print('Error in createHesabPaySession: $e');
      }
      return (data: null, statusCode: 500, message: e.toString());
    }
  }

  /// Verifies with the backend whether [orderId] / [invoiceId] has been paid.
  ///
  /// Queries `/v1/customer/payments/{invoiceId}` and falls back to
  /// `/v1/customer/orders/{orderId}`.
  Future<PaymentVerificationResult> checkOrderPaymentStatus({
    required int orderId,
    int? invoiceId,
  }) async {
    _isVerifying = true;
    notifyListeners();

    try {
      if (invoiceId != null && invoiceId > 0) {
        final payRes = await ApiService.instance.get(
          '/v1/customer/payments/$invoiceId',
        );
        if (payRes.isSuccess && payRes.data is Map) {
          final result = parsePaymentEndpointVerification(payRes.data as Map);
          await _syncOrderPaymentFlag(orderId, result.isPaid);
          _isVerifying = false;
          notifyListeners();
          return result;
        }
      }

      if (orderId > 0) {
        final orderRes = await ApiService.instance.get(
          '/v1/customer/orders/$orderId',
        );
        if (orderRes.isSuccess && orderRes.data is Map) {
          final result = parseOrderEndpointVerification(orderRes.data as Map);
          await _syncOrderPaymentFlag(orderId, result.isPaid);
          _isVerifying = false;
          notifyListeners();
          return result;
        }
      }

      _isVerifying = false;
      notifyListeners();
      return PaymentVerificationResult.unpaid(
        message: 'Could not retrieve payment status',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error verifying order payment status: $e');
      }
      _isVerifying = false;
      notifyListeners();
      return PaymentVerificationResult.unpaid(message: e.toString());
    }
  }

  Future<void> _syncOrderPaymentFlag(int orderId, bool isPaid) async {
    if (orderId <= 0) {
      return;
    }
    await AppDataManager.instance.updateOrderPaymentStatus(
      orderId: orderId,
      isPaid: isPaid,
      statusText: isPaid ? 'paid' : 'unpaid',
    );
  }

  /// Verifies a specific HesabPay gateway [sessionId] via
  /// `POST /v1/customer/payments/hesabpay/verify`.
  Future<bool> verifyHesabPaySession(String sessionId) async {
    final result = await verifyHesabPaySessionDetailed(sessionId);
    return result.isPaid;
  }

  /// Detailed HesabPay verification returning payment state, server data, and message.
  Future<({bool isPaid, Map<String, dynamic>? data, String? message})>
  verifyHesabPaySessionDetailed(String sessionId) async {
    try {
      final res = await ApiService.instance.post(
        '/v1/customer/payments/hesabpay/verify',
        body: {'session_id': sessionId},
      );
      if (res.isSuccess && res.data is Map) {
        final raw = Map<String, dynamic>.from(res.data as Map);
        final d = raw['data'] is Map
            ? Map<String, dynamic>.from(raw['data'] as Map)
            : raw;
        final statusStr = (d['status'] ?? d['payment_status'] ?? '')
            .toString()
            .toLowerCase();
        final paid =
            d['success'] == true ||
            d['verified'] == true ||
            d['is_paid'] == true ||
            statusStr == 'paid' ||
            statusStr == 'completed' ||
            statusStr == 'successful' ||
            statusStr == 'success';
        return (
          isPaid: paid,
          data: d,
          message: raw['message']?.toString() ?? res.message,
        );
      }
      return (isPaid: false, data: null, message: res.message);
    } catch (e) {
      return (isPaid: false, data: null, message: e.toString());
    }
  }

  /// Fetches payment or invoice detail via `GET /v1/customer/payments/{id}`.
  Future<Map<String, dynamic>?> fetchPaymentDetail(int id) async {
    try {
      final res = await ApiService.instance.get('/v1/customer/payments/$id');
      if (res.isSuccess && res.data is Map) {
        final raw = Map<String, dynamic>.from(res.data as Map);
        return raw['data'] is Map
            ? Map<String, dynamic>.from(raw['data'] as Map)
            : raw;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in fetchPaymentDetail: $e');
      }
    }
    return null;
  }

  /// Fetches invoice receipt details via `GET /v1/customer/payments/receipt/{invoiceId}`.
  Future<Map<String, dynamic>?> fetchPaymentReceipt(int invoiceId) async {
    try {
      final res = await ApiService.instance.get(
        '/v1/customer/payments/receipt/$invoiceId',
      );
      if (res.isSuccess && res.data is Map) {
        final raw = Map<String, dynamic>.from(res.data as Map);
        return raw['data'] is Map
            ? Map<String, dynamic>.from(raw['data'] as Map)
            : raw;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in fetchPaymentReceipt: $e');
      }
    }
    return null;
  }

  /// Calculates remaining time before [expiresAt] expires.
  Duration getRemainingExpiryTime(DateTime? expiresAt) {
    if (expiresAt == null) {
      return Duration.zero;
    }
    final now = DateTime.now();
    if (now.isAfter(expiresAt)) {
      return Duration.zero;
    }
    return expiresAt.difference(now);
  }

  /// Checks whether [expiresAt] has passed.
  bool isLinkExpired(DateTime? expiresAt) {
    if (expiresAt == null) {
      return true;
    }
    return DateTime.now().isAfter(expiresAt);
  }

  /// Formats [duration] as `mm:ss` (e.g. `28:45`).
  String formatCountdown(Duration duration) {
    if (duration <= Duration.zero) {
      return '00:00';
    }
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
