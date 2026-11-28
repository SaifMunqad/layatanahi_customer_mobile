import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/external_launcher_service.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Launches a HesabPay checkout session for [order] and verifies on return.
Future<void> launchOrderHesabPayFlow({
  required BuildContext context,
  required UserOrder order,
  required Color brandColor,
  required VoidCallback onSessionSettled,
  required Future<void> Function(String? sessionId) onVerifyReturned,
}) async {
  final l10n = AppLocalizations.of(context);
  if (order.invoiceId == null || order.invoiceId! <= 0) {
    AppToast.error(
      l10n?.paymentSessionFailed ?? 'Could not start HesabPay payment session.',
    );
    return;
  }

  var url = order.paymentUrl?.trim();
  var sessionId = order.sessionId?.trim();
  final hasTimeRemaining =
      url != null && url.isNotEmpty && !order.isPaymentExpired;

  try {
    if (!hasTimeRemaining) {
      AppToast.info(
        l10n?.paymentSessionStarted ?? 'Opening HesabPay checkout session...',
      );
      final res = await PaymentService.instance.createHesabPaySessionDetailed(
        order.invoiceId!,
      );
      if (res.data != null && res.data!['payment_url'] != null) {
        url = res.data!['payment_url'].toString();
        sessionId = res.data!['session_id']?.toString();
        final expiresAt = _resolveExpiresAt(res.data!);

        await AppDataManager.instance.saveOrUpdateOrder({
          'id': order.id?.toString() ?? '',
          'order_number': order.orderNumber,
          'invoice_id': order.invoiceId?.toString(),
          'session_id': ?sessionId,
          'payment_url': url,
          'payment_expires_at': expiresAt.toIso8601String(),
        });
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
  } finally {
    onSessionSettled();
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

/// Verifies whether [order] was paid after returning from HesabPay.
Future<void> verifyOrderHesabPayStatus({
  required BuildContext context,
  required UserOrder order,
  String? sessionId,
  required Future<void> Function() onRefreshOrdersAndPayments,
}) async {
  final l10n = AppLocalizations.of(context);
  AppToast.info(
    l10n?.verifyingPayment ?? 'Verifying payment with HesabPay...',
  );

  var isPaid = false;
  final effectiveSessionId = sessionId ?? order.sessionId;
  if (effectiveSessionId != null && effectiveSessionId.trim().isNotEmpty) {
    final verifyRes =
        await PaymentService.instance.verifyHesabPaySessionDetailed(
      effectiveSessionId.trim(),
    );
    isPaid = verifyRes.isPaid;
  }

  if (!isPaid) {
    final statusRes = await PaymentService.instance.checkOrderPaymentStatus(
      orderId: order.id ??
          int.tryParse(order.orderNumber.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0,
      invoiceId: order.invoiceId,
    );
    isPaid = statusRes.isPaid;
  } else if (order.id != null) {
    await AppDataManager.instance.updateOrderPaymentStatus(
      orderId: order.id!,
      isPaid: true,
      statusText: 'paid',
    );
  }

  await onRefreshOrdersAndPayments();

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

/// Shows the confirmation dialog and cancels [order] when confirmed.
Future<bool> confirmAndCancelUserOrder({
  required BuildContext context,
  required UserOrder order,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n?.cancelOrderTitle ?? 'Cancel Order?'),
      content: Text(
        l10n?.cancelOrderConfirmMessage(order.orderNumber) ??
            'Are you sure you want to cancel order ${order.orderNumber}? If the order is still pending, this action will cancel it.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n?.keepOrder ?? 'Keep Order'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n?.confirmCancelOrder ?? 'Yes, Cancel Order'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Prompts for confirmation and cancels [order] via [AppDataManager].
Future<bool> cancelUserOrderWithFeedback({
  required BuildContext context,
  required UserOrder order,
  required VoidCallback onStart,
  required VoidCallback onDone,
}) async {
  if (order.id == null) return false;
  final l10n = AppLocalizations.of(context);
  final confirmed = await confirmAndCancelUserOrder(
    context: context,
    order: order,
  );
  if (!confirmed || !context.mounted) return false;

  onStart();
  try {
    final res = await AppDataManager.instance.cancelOrder(order.id!);
    if (!context.mounted) return false;
    if (res.success) {
      AppToast.success(
        res.message ??
            (l10n?.orderCancelledSuccess ?? 'Order cancelled successfully.'),
      );
      return true;
    }
    AppToast.error(
      res.message ??
          (l10n?.orderCancelNotAllowed ??
              'This order can no longer be cancelled.'),
    );
    return res.statusCode == 422;
  } finally {
    onDone();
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
