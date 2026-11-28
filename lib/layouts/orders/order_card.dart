import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/orders/order_badges.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';
import 'package:layatanahi_mobile/services/payment_service.dart';
import 'package:layatanahi_mobile/widgets/price_tag.dart';

/// Card summarizing a customer order with conditional Pay and Cancel actions.
class OrderCard extends StatelessWidget {
  /// Order displayed by this card.
  final UserOrder order;

  /// Accent color for action controls and totals.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Whether the card should expand vertically inside a grid cell.
  final bool expandInGrid;

  /// Localized text for the order status badge.
  final String orderStatusText;

  /// Localized text for the payment status badge.
  final String paymentStatusText;

  /// Whether cancellation is currently in progress for [order].
  final bool isCancelling;

  /// Whether a payment session is currently opening for [order].
  final bool isPaying;

  /// Callback invoked when the card is tapped to view order details.
  final VoidCallback onTap;

  /// Optional callback invoked when tapping the Pay button.
  final VoidCallback? onPayNow;

  /// Optional callback invoked when tapping the Cancel button.
  final VoidCallback? onCancel;

  /// Creates an [OrderCard].
  const OrderCard({
    super.key,
    required this.order,
    required this.brandColor,
    required this.isDark,
    required this.expandInGrid,
    required this.orderStatusText,
    required this.paymentStatusText,
    required this.isCancelling,
    required this.isPaying,
    required this.onTap,
    this.onPayNow,
    this.onCancel,
  });

  Widget _buildHesabPayTimerChip(AppLocalizations? l10n) {
    final remaining = PaymentService.instance.getRemainingExpiryTime(
      order.paymentExpiresAt,
    );
    final isExpired = order.isPaymentExpired;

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
                        Flexible(
                          child: Text(
                            order.orderNumber,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        OrderStatusBadge(
                          status: order.orderStatus,
                          text: orderStatusText,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (order.canPay &&
                      order.paymentExpiresAt != null &&
                      !order.isPaymentExpired &&
                      order.paymentStatus != OrderPaymentStatus.paid) ...[
                    _buildHesabPayTimerChip(l10n),
                    const SizedBox(width: 6),
                  ],
                  OrderPaymentBadge(
                    status: order.paymentStatus,
                    text: paymentStatusText,
                  ),
                ],
              ),
              if (order.invoiceNumber != null &&
                  order.invoiceNumber!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${l10n?.invoiceNumberLabel ?? 'Invoice #'}: ${order.invoiceNumber}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: brandColor.withValues(alpha: 0.15),
                    backgroundImage: order.businessAvatarUrl != null
                        ? NetworkImage(order.businessAvatarUrl!)
                        : null,
                    child: order.businessAvatarUrl == null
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
                          order.businessName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          order.branchName,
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
                    AppDateFormatter.formatShortDate(order.orderDate),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                order.items.map((i) => '${i.quantity}x ${i.title}').join(', '),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (expandInGrid) const Spacer() else const SizedBox(height: 10),
              const Divider(height: 14),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${l10n?.totalLabel ?? 'Total:'} ',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: PriceTag(
                              price: NumberFormat('#,###')
                                  .format(order.totalAmount),
                              fontSize: 15,
                              brandColor: brandColor,
                              isDark: isDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (onPayNow != null)
                          OrderCardActionChip(
                            label: l10n?.pay ?? 'Pay',
                            icon: Icons.payment_rounded,
                            color: brandColor,
                            bgColor: brandColor.withValues(alpha: 0.16),
                            isBusy: isPaying,
                            onTap: onPayNow,
                          ),
                        if (onCancel != null)
                          OrderCardActionChip(
                            label: l10n?.cancel ?? 'Cancel',
                            icon: Icons.cancel_outlined,
                            color: Colors.red.shade600,
                            bgColor: Colors.red.withValues(alpha: 0.10),
                            isBusy: isCancelling,
                            onTap: onCancel,
                          ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n?.details ?? 'Details',
                              style: TextStyle(
                                color: brandColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: brandColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
