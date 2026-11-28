import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_helpers.dart';
import 'package:layatanahi_mobile/models/payment_record.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/price_tag.dart';

/// Card summarizing a customer payment transaction or unpaid invoice.
class PaymentCard extends StatelessWidget {
  /// Payment record displayed by this card.
  final PaymentRecord payment;

  /// Accent color for action chips and price tags.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Whether the card should expand vertically inside a grid cell.
  final bool expandInGrid;

  /// Localized text label rendered inside the status badge.
  final String statusBadgeText;

  /// Callback invoked when tapping the card to inspect the full receipt.
  final VoidCallback onTap;

  /// Optional callback invoked when tapping the inline Pay button.
  final VoidCallback? onPayNow;

  /// Creates a [PaymentCard].
  const PaymentCard({
    super.key,
    required this.payment,
    required this.brandColor,
    required this.isDark,
    required this.expandInGrid,
    required this.statusBadgeText,
    required this.onTap,
    this.onPayNow,
  });

  Widget _buildHesabPayTimerChip(AppLocalizations? l10n) {
    final remaining = PaymentService.instance.getRemainingExpiryTime(
      payment.expiresAt,
    );
    final isExpired = payment.isExpired;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isExpired
            ? Colors.red.withValues(alpha: 0.12)
            : Colors.amber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isExpired
              ? Colors.red.withValues(alpha: 0.3)
              : Colors.amber.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
            size: 11,
            color: isExpired ? Colors.red.shade700 : Colors.amber.shade900,
          ),
          const SizedBox(width: 3),
          Text(
            isExpired
                ? (l10n?.expiredLabel ?? 'Expired')
                : PaymentService.instance.formatCountdown(remaining),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isExpired ? Colors.red.shade700 : Colors.amber.shade900,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final hasValidAvatar = payment.businessAvatarUrl != null &&
        payment.businessAvatarUrl!.isNotEmpty &&
        payment.businessAvatarUrl!.startsWith('http');

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: expandInGrid ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.receipt_rounded,
                          size: 16,
                          color: brandColor,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            payment.invoiceNumber ?? payment.orderNumber,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (payment.canPay &&
                          payment.expiresAt != null &&
                          !payment.isExpired) ...[
                        _buildHesabPayTimerChip(l10n),
                        const SizedBox(width: 6),
                      ],
                      PaymentStatusBadge(
                        status: payment.status,
                        text: statusBadgeText,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    backgroundImage: hasValidAvatar
                        ? NetworkImage(payment.businessAvatarUrl!)
                        : null,
                    child: !hasValidAvatar
                        ? Icon(
                            Icons.storefront_rounded,
                            size: 14,
                            color: brandColor,
                          )
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.businessName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          payment.branchName,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    AppDateFormatter.formatShortDate(payment.date),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                payment.purchaseDescription,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (expandInGrid) const Spacer() else const SizedBox(height: 10),
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      payment.paymentMethod,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (onPayNow != null) ...[
                    InkWell(
                      onTap: onPayNow,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: brandColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n?.pay ?? 'Pay',
                          style: TextStyle(
                            color: brandColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  PriceTag(
                    price: NumberFormat('#,###').format(payment.amount),
                    fontSize: 15,
                    brandColor: brandColor,
                    isDark: isDark,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
