import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/models/payment_record.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Launches a HesabPay checkout session for [payment] and verifies on return.
Future<void> launchPaymentHesabPayFlow({
  required BuildContext context,
  required PaymentRecord payment,
  required Color brandColor,
  required Future<void> Function(String? sessionId) onVerifyReturned,
}) async {
  final l10n = AppLocalizations.of(context);
  final invoiceId = payment.invoiceId;
  if (invoiceId == null || invoiceId <= 0) {
    AppToast.error(
      l10n?.paymentSessionFailed ?? 'Could not start HesabPay payment session.',
    );
    return;
  }

  if (payment.isExpired &&
      payment.status != PaymentRecordStatus.paid &&
      payment.status != PaymentRecordStatus.refunded) {
    await AppDataManager.instance.pruneExpiredAndOrphanedPayments();
    if (context.mounted) {
      AppToast.info(
        l10n?.paymentLinkExpired ?? 'Payment link expired (30 min limit)',
      );
    }
    return;
  }

  var url = payment.paymentUrl?.trim();
  var sessionId = payment.sessionId?.trim();
  final hasTimeRemaining = url != null && url.isNotEmpty && !payment.isExpired;

  if (!hasTimeRemaining) {
    AppToast.info(
      l10n?.paymentSessionStarted ?? 'Opening HesabPay checkout session...',
    );
    final res = await PaymentService.instance.createHesabPaySessionDetailed(
      invoiceId,
    );
    if (res.data != null && res.data!['payment_url'] != null) {
      url = res.data!['payment_url'].toString();
      sessionId = res.data!['session_id']?.toString();
      final expiresAt = _resolveExpiresAt(res.data!);
      if (payment.orderId != null || payment.orderNumber.isNotEmpty) {
        await AppDataManager.instance.saveOrUpdateOrder({
          if (payment.orderId != null) 'id': payment.orderId.toString(),
          'order_number': payment.orderNumber,
          'invoice_id': invoiceId.toString(),
          'session_id': ?sessionId,
          'payment_url': url,
          'payment_expires_at': expiresAt.toIso8601String(),
        });
      }
    } else {
      if (context.mounted) {
        AppToast.error(
          res.message ??
              (l10n?.paymentSessionFailed ??
                  'Could not start HesabPay payment session.'),
        );
      }
      return;
    }
  }

  if (!context.mounted || url.isEmpty) return;

  await ExternalLauncherService.openWebsite(
    context,
    url,
    title: l10n?.hesabPaySecureCheckout ?? 'HesabPay Secure Checkout',
    brandColor: brandColor,
    onReturned: () async {
      if (context.mounted) {
        await onVerifyReturned(sessionId);
      }
    },
  );
}

/// Verifies whether [payment] was settled after returning from HesabPay.
Future<void> verifyPaymentHesabPayStatus({
  required BuildContext context,
  required PaymentRecord payment,
  String? sessionId,
  required Future<void> Function() onReloadPayments,
}) async {
  final l10n = AppLocalizations.of(context);
  AppToast.info(
    l10n?.verifyingPayment ?? 'Verifying payment with HesabPay...',
  );

  var isPaid = false;
  final effectiveSessionId = sessionId ?? payment.sessionId;
  if (effectiveSessionId != null && effectiveSessionId.trim().isNotEmpty) {
    final verifyRes =
        await PaymentService.instance.verifyHesabPaySessionDetailed(
      effectiveSessionId.trim(),
    );
    isPaid = verifyRes.isPaid;
  }

  if (!isPaid) {
    final res = await PaymentService.instance.checkOrderPaymentStatus(
      orderId: payment.orderId ??
          int.tryParse(
            payment.orderNumber.replaceAll(RegExp(r'[^0-9]'), ''),
          ) ??
          0,
      invoiceId: payment.invoiceId ?? payment.id,
    );
    isPaid = res.isPaid;
  } else {
    await AppDataManager.instance.updateOrderPaymentStatus(
      orderId: payment.orderId ?? payment.invoiceId ?? payment.id ?? '',
      isPaid: true,
      statusText: 'paid',
    );
  }

  await onReloadPayments();
  if (AppController.instance.isLoggedIn) {
    await AppDataManager.instance.fetchUserOrders(forceRefresh: true);
  }

  if (!context.mounted) return;
  if (isPaid) {
    AppToast.success(
      l10n?.paymentConfirmedPaid ?? 'Payment confirmed! Order marked as Paid.',
    );
  } else {
    AppToast.info(
      l10n?.paymentStillPending ?? 'Payment still pending / unpaid.',
    );
  }
}

DateTime _resolveExpiresAt(Map<String, dynamic> data) {
  final rawExp = data['payment_expires_at'] ?? data['expires_at'];
  if (rawExp != null) {
    final parsed = DateTime.tryParse(rawExp.toString());
    if (parsed != null) return parsed;
  } else if (data['expires_in'] != null) {
    final secs = int.tryParse(data['expires_in'].toString());
    if (secs != null && secs > 0) {
      return DateTime.now().add(Duration(seconds: secs));
    }
  }
  return DateTime.now().add(PaymentService.linkValidityDuration);
}
