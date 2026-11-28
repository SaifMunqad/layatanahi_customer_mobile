import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/orders/delivery_order_card.dart';
import 'package:layatanahi_mobile/layouts/orders/order_card.dart';
import 'package:layatanahi_mobile/layouts/orders/order_localization_helpers.dart';
import 'package:layatanahi_mobile/layouts/orders/orders_page_widgets.dart';
import 'package:layatanahi_mobile/models/user_order.dart';

/// Responsive list or two-column grid of orders and delivery tracking cards.
class OrdersListOrGridView extends StatelessWidget {
  /// Filtered orders to render.
  final List<UserOrder> orders;

  /// Active tab index (`0` for Orders, `1` for Delivery Tracking).
  final int activeTab;

  /// Accent color passed through to cards.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Whether another page of orders is currently loading.
  final bool isLoadingMore;

  /// ID of the order currently being cancelled, if any.
  final int? cancellingOrderId;

  /// ID of the order currently opening a payment session, if any.
  final int? payingOrderId;

  /// Callback invoked when tapping Load More in the pagination footer.
  final VoidCallback onLoadMore;

  /// Callback invoked when tapping an order card or its Details action.
  final void Function(UserOrder order, {bool allowActions}) onOpenDetails;

  /// Callback invoked when tapping Track Delivery on a delivery card.
  final ValueChanged<UserOrder> onOpenTracking;

  /// Callback invoked when tapping Pay on an unpaid order card.
  final ValueChanged<UserOrder> onPayWithHesabPay;

  /// Callback invoked when tapping Cancel on a cancellable order card.
  final ValueChanged<UserOrder> onCancelOrder;

  /// Creates an [OrdersListOrGridView].
  const OrdersListOrGridView({
    super.key,
    required this.orders,
    required this.activeTab,
    required this.brandColor,
    required this.isDark,
    required this.isLoadingMore,
    required this.cancellingOrderId,
    required this.payingOrderId,
    required this.onLoadMore,
    required this.onOpenDetails,
    required this.onOpenTracking,
    required this.onPayWithHesabPay,
    required this.onCancelOrder,
  });

  Widget _buildCard(
    UserOrder order,
    AppLocalizations? l10n, {
    required bool expandInGrid,
  }) {
    if (activeTab == 1) {
      return DeliveryOrderCard(
        order: order,
        brandColor: brandColor,
        isDark: isDark,
        expandInGrid: expandInGrid,
        deliveryStateLabel: localizedOrderDeliveryStateLabel(order, l10n),
        onTrack: () => onOpenTracking(order),
        onViewDetails: () => onOpenDetails(order, allowActions: false),
      );
    }
    return OrderCard(
      order: order,
      brandColor: brandColor,
      isDark: isDark,
      expandInGrid: expandInGrid,
      orderStatusText: localizedOrderStatusLabel(order.orderStatus, l10n),
      paymentStatusText:
          localizedOrderPaymentStatusLabel(order.paymentStatus, l10n),
      isCancelling: cancellingOrderId != null && cancellingOrderId == order.id,
      isPaying: payingOrderId != null && payingOrderId == order.id,
      onTap: () => onOpenDetails(order),
      onPayNow: order.canPay ? () => onPayWithHesabPay(order) : null,
      onCancel: order.canCancel ? () => onCancelOrder(order) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = AppResponsive.isTablet(context);
        final isLandscape = AppResponsive.isLandscape(context);
        final useTwoColumns =
            isTablet || (isLandscape && constraints.maxWidth > 700);

        if (useTwoColumns) {
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: AppResponsive.padding(
                  context,
                  vertical: 12.0,
                  defaultHorizontal: 20.0,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: activeTab == 0 ? 255 : 260,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _buildCard(orders[index], l10n, expandInGrid: true),
                    childCount: orders.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: OrdersPaginationFooter(
                  isLoadingMore: isLoadingMore,
                  isDark: isDark,
                  onLoadMore: onLoadMore,
                ),
              ),
            ],
          );
        }

        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppResponsive.padding(
            context,
            vertical: 12.0,
            defaultHorizontal: 20.0,
          ),
          itemCount: orders.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == orders.length) {
              return OrdersPaginationFooter(
                isLoadingMore: isLoadingMore,
                isDark: isDark,
                onLoadMore: onLoadMore,
              );
            }
            return _buildCard(orders[index], l10n, expandInGrid: false);
          },
        );
      },
    );
  }
}
