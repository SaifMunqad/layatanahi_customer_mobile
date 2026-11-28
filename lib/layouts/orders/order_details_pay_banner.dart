import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';

/// Highlighted HesabPay action banner shown inside order details when unpaid.
class OrderDetailsPayBanner extends StatelessWidget {
  /// Order awaiting payment.
  final UserOrder order;

  /// Accent color for the primary payment button.
  final Color brandColor;

  /// Whether dark mode surfaces should be applied.
  final bool isDark;

  /// Callback invoked when tapping Pay with HesabPay.
  final VoidCallback onPayNow;

  /// Callback invoked when tapping Check Status.
  final VoidCallback onCheckStatus;

  /// Creates an [OrderDetailsPayBanner].
  const OrderDetailsPayBanner({
    super.key,
    required this.order,
    required this.brandColor,
    required this.isDark,
    required this.onPayNow,
    required this.onCheckStatus,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remaining = PaymentService.instance.getRemainingExpiryTime(
      order.paymentExpiresAt,
    );
    final isExpired = order.isPaymentExpired;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (order.paymentExpiresAt != null && !isExpired) ...[
            Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 18,
                  color: Colors.amber.shade900,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n?.paymentExpiresIn(
                          PaymentService.instance.formatCountdown(remaining),
                        ) ??
                        'Expires in: ${PaymentService.instance.formatCountdown(remaining)} (30 min max)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: onPayNow,
                  icon: const Icon(Icons.payment_rounded, size: 16),
                  label: Text(
                    l10n?.payWithHesabPay ?? 'Pay with HesabPay',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : Colors.black87,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onCheckStatus,
                child: Text(
                  l10n?.checkStatus ?? 'Check Status',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
