import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/orders/order_badges.dart';
import 'package:layatanahi_mobile/models/user_order.dart';
import 'package:layatanahi_mobile/widgets/price_tag.dart';

/// Delivery-focused order card for the Delivery Tracking tab.
///
/// Deliberately omits Cancel, Delete, and Pay actions per API contract.
class DeliveryOrderCard extends StatelessWidget {
  /// Order whose delivery information is displayed.
  final UserOrder order;

  /// Accent color for action controls and totals.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Whether the card should expand vertically inside a grid cell.
  final bool expandInGrid;

  /// Localized delivery state label.
  final String deliveryStateLabel;

  /// Callback invoked to open the live delivery tracking sheet.
  final VoidCallback onTrack;

  /// Callback invoked to open read-only order details.
  final VoidCallback onViewDetails;

  /// Creates a [DeliveryOrderCard].
  const DeliveryOrderCard({
    super.key,
    required this.order,
    required this.brandColor,
    required this.isDark,
    required this.expandInGrid,
    required this.deliveryStateLabel,
    required this.onTrack,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final cardBorder = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;
    final deliveryStatus = UserOrder.parseOrderStatus(
      order.deliveryState ?? order.rawOrderStatus,
    );

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTrack,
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
                    child: Text(
                      order.orderNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  OrderStatusBadge(
                    status: deliveryStatus,
                    text: deliveryStateLabel,
                  ),
                ],
              ),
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
                    child: Text(
                      '${order.businessName} • ${order.branchName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    size: 14,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${l10n?.trackingNumberLabel ?? 'Tracking #'}: ${(order.trackingNumber != null && order.trackingNumber!.isNotEmpty) ? order.trackingNumber! : (l10n?.notAssignedYet ?? 'Not assigned yet')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
              if (order.shipmentMethod != null &&
                  order.shipmentMethod!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 14,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${l10n?.shipmentMethodLabel ?? 'Shipment Method'}: ${order.shipmentMethod!}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (order.deliveryPosition != null &&
                  order.deliveryPosition!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: brandColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        order.deliveryPosition!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: brandColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF131A22)
                                : const Color(0xFFF3F5F8),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n?.itemCountLabel(order.itemCount) ??
                                '${order.itemCount} items',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: PriceTag(
                              price: NumberFormat('#,###')
                                  .format(order.totalAmount),
                              fontSize: 14,
                              brandColor: brandColor,
                              isDark: isDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          onPressed: onTrack,
                          style: TextButton.styleFrom(
                            foregroundColor: brandColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(
                            Icons.track_changes_rounded,
                            size: 15,
                          ),
                          label: Text(
                            l10n?.trackOrder ?? 'Track Order',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: onViewDetails,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Text(
                              l10n?.view ?? 'View',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey.shade300
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ),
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
