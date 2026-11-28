import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/models/user_order.dart';

/// Filter keys shown on the main Orders tab.
const List<String> orderTabFilterKeys = [
  'all',
  'pending',
  'processing',
  'shipped',
  'delivered',
  'completed',
  'cancelled',
];

/// Filter keys shown on the Delivery Tracking tab.
const List<String> deliveryTabFilterKeys = [
  'all',
  'pending',
  'processing',
  'in_transit',
  'out_for_delivery',
  'delivered',
  'cancelled',
];

/// Filters [orders] according to the active tab, status filter, and search text.
List<UserOrder> filterUserOrders({
  required List<UserOrder> orders,
  required int activeTab,
  required String selectedOrderFilter,
  required String selectedDeliveryFilter,
  required String deliverySearchQuery,
}) {
  if (activeTab == 0) {
    if (selectedOrderFilter == 'all') return orders;
    return orders.where((order) {
      switch (selectedOrderFilter) {
        case 'pending':
          return order.orderStatus == OrderStatus.pending;
        case 'processing':
          return order.orderStatus == OrderStatus.processing ||
              order.orderStatus == OrderStatus.processed;
        case 'shipped':
          return order.orderStatus == OrderStatus.shipped ||
              order.orderStatus == OrderStatus.inTransit ||
              order.orderStatus == OrderStatus.outForDelivery;
        case 'delivered':
          return order.orderStatus == OrderStatus.delivered;
        case 'completed':
          return order.orderStatus == OrderStatus.completed;
        case 'cancelled':
          return order.orderStatus == OrderStatus.cancelled;
        default:
          return true;
      }
    }).toList();
  }

  final query = deliverySearchQuery.trim().toLowerCase();
  return orders.where((order) {
    if (selectedDeliveryFilter != 'all') {
      final state = (order.deliveryState ?? order.rawOrderStatus).toLowerCase();
      var matchesState = false;
      switch (selectedDeliveryFilter) {
        case 'pending':
          matchesState =
              order.orderStatus == OrderStatus.pending ||
              state.contains('pending');
          break;
        case 'processing':
          matchesState =
              order.orderStatus == OrderStatus.processing ||
              order.orderStatus == OrderStatus.processed ||
              state.contains('process');
          break;
        case 'in_transit':
          matchesState =
              order.orderStatus == OrderStatus.inTransit ||
              order.orderStatus == OrderStatus.shipped ||
              state.contains('transit') ||
              state.contains('ship');
          break;
        case 'out_for_delivery':
          matchesState =
              order.orderStatus == OrderStatus.outForDelivery ||
              state.contains('out_for_delivery') ||
              state.contains('out for delivery');
          break;
        case 'delivered':
          matchesState =
              order.orderStatus == OrderStatus.delivered ||
              order.orderStatus == OrderStatus.completed ||
              state.contains('deliver') ||
              state == 'completed';
          break;
        case 'cancelled':
          matchesState =
              order.orderStatus == OrderStatus.cancelled ||
              state.contains('cancel');
          break;
      }
      if (!matchesState) return false;
    }

    if (query.isNotEmpty) {
      final haystack = [
        order.orderNumber,
        order.invoiceNumber ?? '',
        order.trackingNumber ?? '',
        order.businessName,
        order.branchName,
        order.shipmentMethod ?? '',
        order.deliveryPosition ?? '',
      ].join(' ').toLowerCase();
      if (!haystack.contains(query)) return false;
    }

    return true;
  }).toList();
}

/// Returns a localized chip label for the given filter [key].
String localizedOrderFilterLabel(String key, AppLocalizations? l10n) {
  switch (key) {
    case 'all':
      return l10n?.filterAll ?? 'All';
    case 'pending':
      return l10n?.statusPending ?? 'Pending';
    case 'processing':
      return l10n?.statusProcessing ?? 'Processing';
    case 'processed':
      return l10n?.statusProcessed ?? 'Processed';
    case 'shipped':
      return l10n?.statusShipped ?? 'Shipped';
    case 'in_transit':
      return l10n?.statusInTransit ?? 'In Transit';
    case 'out_for_delivery':
      return l10n?.statusOutForDelivery ?? 'Out for Delivery';
    case 'delivered':
      return l10n?.statusDelivered ?? 'Delivered';
    case 'completed':
      return l10n?.statusCompleted ?? 'Completed';
    case 'cancelled':
      return l10n?.statusCancelled ?? 'Cancelled';
    default:
      return key;
  }
}

/// Returns a localized label for an [OrderStatus].
String localizedOrderStatusLabel(OrderStatus status, AppLocalizations? l10n) {
  switch (status) {
    case OrderStatus.pending:
      return l10n?.statusPending ?? 'Pending';
    case OrderStatus.processing:
      return l10n?.statusProcessing ?? 'Processing';
    case OrderStatus.processed:
      return l10n?.statusProcessed ?? 'Processed';
    case OrderStatus.shipped:
      return l10n?.statusShipped ?? 'Shipped';
    case OrderStatus.inTransit:
      return l10n?.statusInTransit ?? 'In Transit';
    case OrderStatus.outForDelivery:
      return l10n?.statusOutForDelivery ?? 'Out for Delivery';
    case OrderStatus.delivered:
      return l10n?.statusDelivered ?? 'Delivered';
    case OrderStatus.completed:
      return l10n?.statusCompleted ?? 'Completed';
    case OrderStatus.cancelled:
      return l10n?.statusCancelled ?? 'Cancelled';
  }
}

/// Returns a localized label for an [OrderPaymentStatus].
String localizedOrderPaymentStatusLabel(
  OrderPaymentStatus status,
  AppLocalizations? l10n,
) {
  switch (status) {
    case OrderPaymentStatus.paid:
      return l10n?.paymentStatusPaid ?? 'PAID';
    case OrderPaymentStatus.partial:
      return l10n?.paymentStatusPartial ?? 'PARTIAL';
    case OrderPaymentStatus.refunded:
      return l10n?.paymentStatusRefunded ?? 'REFUNDED';
    case OrderPaymentStatus.failed:
      return l10n?.paymentStatusFailed ?? 'FAILED';
    case OrderPaymentStatus.unpaid:
      return l10n?.paymentStatusUnpaid ?? 'UNPAID';
  }
}

/// Returns a localized delivery state label for [order].
String localizedOrderDeliveryStateLabel(
  UserOrder order,
  AppLocalizations? l10n,
) {
  final raw = (order.deliveryState ?? '').trim();
  if (raw.isEmpty) {
    return localizedOrderStatusLabel(order.orderStatus, l10n);
  }
  return localizedOrderStatusLabel(UserOrder.parseOrderStatus(raw), l10n);
}

/// Resolves an existing [UserOrder] by [orderId] or returns a placeholder stub.
UserOrder resolveInitialOrderById(List<UserOrder> orders, int orderId) {
  for (final order in orders) {
    if (order.id == orderId) return order;
  }
  return UserOrder(
    id: orderId,
    orderNumber: '#$orderId',
    businessName: '',
    branchName: '',
    orderDate: DateTime.now(),
    totalAmount: 0,
    paymentStatus: OrderPaymentStatus.unpaid,
    orderStatus: OrderStatus.pending,
    items: const [],
    paymentMethod: '',
    deliveryAddress: '',
  );
}
