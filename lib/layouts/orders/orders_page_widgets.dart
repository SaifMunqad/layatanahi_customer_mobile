import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/orders/order_localization_helpers.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Search input bar shown on the Delivery Tracking tab of `MyOrdersPage`.
class DeliverySearchField extends StatelessWidget {
  /// Text controller backing the search field.
  final TextEditingController controller;

  /// Current search query value.
  final String query;

  /// Whether dark mode colors should be used.
  final bool isDark;

  /// Callback invoked whenever the search text changes.
  final ValueChanged<String> onChanged;

  /// Callback invoked when the clear button is tapped.
  final VoidCallback onClear;

  /// Creates a [DeliverySearchField].
  const DeliverySearchField({
    super.key,
    required this.controller,
    required this.query,
    required this.isDark,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade300;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText:
              l10n?.searchDeliveriesHint ??
              'Search order #, tracking #, seller...',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: onClear,
                )
              : null,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          filled: true,
          fillColor: isDark ? const Color(0xFF1B232D) : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: borderColor),
          ),
        ),
      ),
    );
  }
}

/// Horizontal row of status/delivery filter chips for `MyOrdersPage`.
class OrdersFilterChipBar extends StatelessWidget {
  /// Ordered filter keys to display.
  final List<String> filterKeys;

  /// Currently active filter key.
  final String selectedFilterKey;

  /// Accent color for the active chip.
  final Color brandColor;

  /// Whether dark mode styling should be applied.
  final bool isDark;

  /// Callback invoked when a filter chip is selected.
  final ValueChanged<String> onSelected;

  /// Creates an [OrdersFilterChipBar].
  const OrdersFilterChipBar({
    super.key,
    required this.filterKeys,
    required this.selectedFilterKey,
    required this.brandColor,
    required this.isDark,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: filterKeys.map((filterKey) {
          final isSelected = selectedFilterKey == filterKey;
          final label = localizedOrderFilterLabel(filterKey, l10n);
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8.0),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              showCheckmark: false,
              shape: const StadiumBorder(),
              selectedColor: brandColor.withValues(alpha: 0.18),
              labelStyle: TextStyle(
                color: isSelected
                    ? brandColor
                    : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              side: BorderSide(
                color: isSelected
                    ? brandColor
                    : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300),
              ),
              onSelected: (selected) {
                if (selected) onSelected(filterKey);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Pagination footer displaying page counts and a Load More button for orders.
class OrdersPaginationFooter extends StatelessWidget {
  /// Whether more orders are currently being fetched.
  final bool isLoadingMore;

  /// Whether dark mode text colors should be applied.
  final bool isDark;

  /// Callback invoked when tapping Load More.
  final VoidCallback onLoadMore;

  /// Creates an [OrdersPaginationFooter].
  const OrdersPaginationFooter({
    super.key,
    required this.isLoadingMore,
    required this.isDark,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (!AppController.instance.isLoggedIn) return const SizedBox.shrink();
    final mgr = AppDataManager.instance;
    if (mgr.ordersTotal <= 0 && !mgr.hasMoreOrders) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          Text(
            l10n?.paginationSummary(
                  mgr.ordersCurrentPage,
                  mgr.ordersLastPage,
                  mgr.ordersTotal,
                ) ??
                'Page ${mgr.ordersCurrentPage} of ${mgr.ordersLastPage} (${mgr.ordersTotal} total)',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          if (mgr.hasMoreOrders) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: isLoadingMore ? null : onLoadMore,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _buildButtonChild(l10n),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButtonChild(AppLocalizations? l10n) {
    return isLoadingMore
        ? Text(l10n?.loadingMore ?? 'Loading more...')
        : Text(l10n?.loadMore ?? 'Load More');
  }
}

/// Empty or loading state shown when no orders match the active filters.
class OrdersEmptyState extends StatelessWidget {
  /// Whether the initial order fetch is currently running.
  final bool isLoading;

  /// Currently selected filter key.
  final String activeFilterKey;

  /// Accent color for the loading spinner.
  final Color brandColor;

  /// Creates an [OrdersEmptyState].
  const OrdersEmptyState({
    super.key,
    required this.isLoading,
    required this.activeFilterKey,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.42,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLoading) ...[
                    CircularProgressIndicator(color: brandColor),
                    const SizedBox(height: 16),
                    Text(
                      l10n?.loadingOrdersFromServer ??
                          'Loading your orders from server...',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ] else ...[
                    Icon(
                      Icons.inbox_outlined,
                      size: 56,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n?.noOrdersFound(
                            localizedOrderFilterLabel(activeFilterKey, l10n),
                          ) ??
                          'No ${localizedOrderFilterLabel(activeFilterKey, l10n)} orders found',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n?.pullDownToRefresh ??
                          'Pull down to refresh or check back later.',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
