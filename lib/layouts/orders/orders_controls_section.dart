import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/orders/order_localization_helpers.dart';
import 'package:layatanahi_mobile/layouts/orders/orders_page_widgets.dart';
import 'package:layatanahi_mobile/widgets/app_segmented_tabs.dart';

/// Header, segmented tab switcher, delivery search bar, and filter chips.
class OrdersControlsSection extends StatelessWidget {
  /// Currently selected tab (`0` for Orders, `1` for Delivery Tracking).
  final int activeTab;

  /// Active status or delivery filter key.
  final String activeFilterKey;

  /// Controller backing the delivery search bar.
  final TextEditingController searchController;

  /// Current delivery search query text.
  final String deliverySearchQuery;

  /// Accent color for tabs and active filter chips.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Callback invoked when switching between Orders and Delivery Tracking.
  final ValueChanged<int> onTabSelected;

  /// Callback invoked when the delivery search text changes.
  final ValueChanged<String> onSearchChanged;

  /// Callback invoked when clearing the delivery search bar.
  final VoidCallback onSearchCleared;

  /// Callback invoked when selecting a filter chip.
  final ValueChanged<String> onFilterSelected;

  /// Creates an [OrdersControlsSection].
  const OrdersControlsSection({
    super.key,
    required this.activeTab,
    required this.activeFilterKey,
    required this.searchController,
    required this.deliverySearchQuery,
    required this.brandColor,
    required this.isDark,
    required this.onTabSelected,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filterKeys = activeTab == 0 ? orderTabFilterKeys : deliveryTabFilterKeys;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: l10n?.myOrders ?? 'My Orders',
          subtitle: l10n?.ordersPageSubtitle ??
              'View, pay or cancel orders and track your deliveries',
          brandColor: brandColor,
          padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 8.0),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: AppSegmentedTabs<int>(
            selectedValue: activeTab,
            brandColor: brandColor,
            items: [
              SegmentItem(
                value: 0,
                label: l10n?.ordersTabOrders ?? 'Orders',
                icon: Icons.receipt_long_rounded,
              ),
              SegmentItem(
                value: 1,
                label: l10n?.ordersTabDelivery ?? 'Delivery Tracking',
                icon: Icons.local_shipping_outlined,
              ),
            ],
            onSelected: onTabSelected,
          ),
        ),
        if (activeTab == 1)
          DeliverySearchField(
            controller: searchController,
            query: deliverySearchQuery,
            isDark: isDark,
            onChanged: onSearchChanged,
            onClear: onSearchCleared,
          ),
        OrdersFilterChipBar(
          filterKeys: filterKeys,
          selectedFilterKey: activeFilterKey,
          brandColor: brandColor,
          isDark: isDark,
          onSelected: onFilterSelected,
        ),
      ],
    );
  }
}
