import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/orders/order_badges.dart';
import 'package:layatanahi_mobile/layouts/orders/order_localization_helpers.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/services/app_date_formatter.dart';

/// Card summarizing tracking number, carrier, position, and delivery address.
class OrderTrackingSummaryCard extends StatelessWidget {
  /// Optional tracking identifier.
  final String? trackingNumber;

  /// Optional shipping method or carrier name.
  final String? shipmentMethod;

  /// Optional current courier/hub location.
  final String? deliveryPosition;

  /// Destination address for the delivery.
  final String deliveryAddress;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Creates an [OrderTrackingSummaryCard].
  const OrderTrackingSummaryCard({
    super.key,
    required this.trackingNumber,
    required this.shipmentMethod,
    required this.deliveryPosition,
    required this.deliveryAddress,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131A22) : const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          OrderDetailRow(
            icon: Icons.qr_code_2_rounded,
            label: l10n?.trackingNumberLabel ?? 'Tracking #',
            value: (trackingNumber != null && trackingNumber!.isNotEmpty)
                ? trackingNumber!
                : (l10n?.notAssignedYet ?? 'Not assigned yet'),
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          OrderDetailRow(
            icon: Icons.local_shipping_outlined,
            label: l10n?.shipmentMethodLabel ?? 'Shipment Method',
            value: (shipmentMethod != null && shipmentMethod!.isNotEmpty)
                ? shipmentMethod!
                : (l10n?.notAssignedYet ?? 'Not assigned yet'),
            isDark: isDark,
          ),
          if (deliveryPosition != null && deliveryPosition!.isNotEmpty) ...[
            const SizedBox(height: 8),
            OrderDetailRow(
              icon: Icons.location_on_outlined,
              label: l10n?.currentPositionLabel ?? 'Current Position',
              value: deliveryPosition!,
              isDark: isDark,
            ),
          ],
          const SizedBox(height: 8),
          OrderDetailRow(
            icon: Icons.home_outlined,
            label: l10n?.deliveryAddressLabel ?? 'Delivery Address',
            value: deliveryAddress,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

/// Renders a single vertical timeline step inside the order tracking sheet.
class OrderTrackingTimelineStepTile extends StatelessWidget {
  /// Step payload to render.
  final OrderTrackingStep step;

  /// Whether this is the first (most recent) step in the timeline.
  final bool isFirst;

  /// Whether this is the last step in the timeline.
  final bool isLast;

  /// Fallback order status if [step] does not carry a status string.
  final OrderStatus fallbackState;

  /// Accent color used for the active timeline marker.
  final Color brandColor;

  /// Whether dark mode styling should be applied.
  final bool isDark;

  /// Creates an [OrderTrackingTimelineStepTile].
  const OrderTrackingTimelineStepTile({
    super.key,
    required this.step,
    required this.isFirst,
    required this.isLast,
    required this.fallbackState,
    required this.brandColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stepStatus = step.status.isNotEmpty
        ? UserOrder.parseOrderStatus(step.status)
        : fallbackState;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: isFirst ? brandColor : Colors.grey.shade400,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedOrderStatusLabel(stepStatus, l10n),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isFirst ? brandColor : null,
                  ),
                ),
                if (step.description != null && step.description!.isNotEmpty)
                  Text(
                    step.description!,
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                    ),
                  ),
                if (step.location != null && step.location!.isNotEmpty)
                  Text(
                    step.location!,
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                if (step.timestamp != null)
                  Text(
                    AppDateFormatter.formatDateTime(step.timestamp!),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
