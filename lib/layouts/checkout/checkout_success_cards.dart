import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/layouts/checkout/checkout_helpers.dart';

/// HesabPay 30-minute expiry countdown and verification action card shown on
/// checkout completion when payment is still pending.
class CheckoutHesabPayCountdownCard extends StatelessWidget {
  /// Whether the temporary payment link has already expired.
  final bool isExpired;

  /// Remaining time before expiry.
  final Duration remainingExpiry;

  /// Whether a payment status verification call is running.
  final bool isVerifyingPayment;

  /// Accent color for the primary payment button.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Primary text color.
  final Color textPrimary;

  /// Callback invoked when tapping Pay with HesabPay / Renew & Pay.
  final VoidCallback onResumePayment;

  /// Callback invoked when tapping Check Status.
  final VoidCallback onVerifyPayment;

  /// Creates a [CheckoutHesabPayCountdownCard].
  const CheckoutHesabPayCountdownCard({
    super.key,
    required this.isExpired,
    required this.remainingExpiry,
    required this.isVerifyingPayment,
    required this.brandColor,
    required this.isDark,
    required this.textPrimary,
    required this.onResumePayment,
    required this.onVerifyPayment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpired
            ? Colors.red.withValues(alpha: 0.08)
            : Colors.amber.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpired
              ? Colors.red.withValues(alpha: 0.3)
              : Colors.amber.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
                color: isExpired ? Colors.red.shade700 : Colors.amber.shade800,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isExpired
                          ? 'Payment Link Expired (30 min limit)'
                          : 'Payment Link Valid for 30 Minutes',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isExpired
                            ? Colors.red.shade700
                            : Colors.amber.shade900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isExpired
                          ? 'The 30-minute window has elapsed. Tap below to renew payment.'
                          : 'Expires in: ${formatCheckoutCountdown(remainingExpiry)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isExpired
                            ? Colors.red.shade600
                            : Colors.amber.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  key: const ValueKey('pay_now_hesabpay_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: onResumePayment,
                  icon: const Icon(Icons.payment_rounded, size: 18),
                  label: Text(
                    isExpired ? 'Renew & Pay' : 'Pay with HesabPay',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  key: const ValueKey('verify_status_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF475569)
                          : const Color(0xFFCBD5E1),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isVerifyingPayment ? null : onVerifyPayment,
                  child: isVerifyingPayment
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Check Status',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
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

/// Summary card displaying reference code, total, method, and payment badge.
class CheckoutOrderSummaryDetailsCard extends StatelessWidget {
  /// Checkout reference number.
  final String referenceCode;

  /// Formatted total amount string.
  final String totalAmount;

  /// Whether HesabPay was selected.
  final bool isHesabPay;

  /// Whether payment is confirmed as paid.
  final bool isPaid;

  /// Accent color for amount highlight.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Card background color.
  final Color cardBg;

  /// Primary text color.
  final Color textPrimary;

  /// Secondary text color.
  final Color textSecondary;

  /// Creates a [CheckoutOrderSummaryDetailsCard].
  const CheckoutOrderSummaryDetailsCard({
    super.key,
    required this.referenceCode,
    required this.totalAmount,
    required this.isHesabPay,
    required this.isPaid,
    required this.brandColor,
    required this.isDark,
    required this.cardBg,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Reference:',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  referenceCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount:',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$totalAmount AFN',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: brandColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment Method:',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isHesabPay
                      ? 'HesabPay Digital Wallet'
                      : 'Cash on Delivery (COD)',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment Status:',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPaid
                      ? Colors.green.withValues(alpha: 0.15)
                      : Colors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isPaid
                        ? Colors.green.withValues(alpha: 0.4)
                        : Colors.amber.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPaid ? Icons.verified_rounded : Icons.pending_rounded,
                      size: 14,
                      color: isPaid
                          ? Colors.green.shade600
                          : Colors.amber.shade800,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPaid ? 'PAID' : 'NOT PAID',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isPaid
                            ? Colors.green.shade600
                            : Colors.amber.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
