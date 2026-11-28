import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/payments/payment_helpers.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';

/// Search input bar for filtering payments by invoice, order, or reference.
class PaymentsSearchField extends StatelessWidget {
  /// Text controller backing the search field.
  final TextEditingController controller;

  /// Current search query value.
  final String query;

  /// Whether dark mode styling should be applied.
  final bool isDark;

  /// Callback invoked whenever the search text changes.
  final ValueChanged<String> onChanged;

  /// Callback invoked when the clear icon is tapped.
  final VoidCallback onClear;

  /// Creates a [PaymentsSearchField].
  const PaymentsSearchField({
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
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 2),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText:
              l10n?.searchPaymentsHint ??
              'Search invoice #, order #, reference...',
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

/// Horizontal row of payment status filter chips for `MyPaymentsPage`.
class PaymentsFilterChipBar extends StatelessWidget {
  /// Currently selected filter key.
  final String selectedFilter;

  /// Accent color for the active filter chip.
  final Color brandColor;

  /// Whether dark mode colors should be used.
  final bool isDark;

  /// Callback invoked when a filter chip is selected.
  final ValueChanged<String> onSelected;

  /// Creates a [PaymentsFilterChipBar].
  const PaymentsFilterChipBar({
    super.key,
    required this.selectedFilter,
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
        children: paymentFilterKeys.map((filterKey) {
          final isSelected = selectedFilter == filterKey;
          final label = localizedPaymentFilterLabel(filterKey, l10n);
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

/// Pagination footer displaying payment page counts and a Load More button.
class PaymentsPaginationFooter extends StatelessWidget {
  /// Whether more payments are currently being fetched.
  final bool isLoadingMore;

  /// Whether dark mode text colors should be applied.
  final bool isDark;

  /// Callback invoked when tapping Load More.
  final VoidCallback onLoadMore;

  /// Creates a [PaymentsPaginationFooter].
  const PaymentsPaginationFooter({
    super.key,
    required this.isLoadingMore,
    required this.isDark,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (!AppController.instance.isLoggedIn) return const SizedBox.shrink();
    final mgr = AppDataManager.instance;
    if (mgr.paymentsTotal <= 0 && !mgr.hasMorePayments) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          Text(
            l10n?.paginationSummary(
                  mgr.paymentsCurrentPage,
                  mgr.paymentsLastPage,
                  mgr.paymentsTotal,
                ) ??
                'Page ${mgr.paymentsCurrentPage} of ${mgr.paymentsLastPage} (${mgr.paymentsTotal} total)',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          if (mgr.hasMorePayments) ...[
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

/// Empty or loading state shown when no payments match the current filter.
class PaymentsEmptyState extends StatelessWidget {
  /// Whether the initial payment fetch is currently running.
  final bool isLoading;

  /// Currently selected payment filter key.
  final String selectedFilter;

  /// Accent color for the loading spinner.
  final Color brandColor;

  /// Creates a [PaymentsEmptyState].
  const PaymentsEmptyState({
    super.key,
    required this.isLoading,
    required this.selectedFilter,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.38,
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
                      l10n?.loadingPaymentsFromServer ??
                          'Loading your payments from server...',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ] else ...[
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 56,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n?.noPaymentsFound(
                            localizedPaymentFilterLabel(selectedFilter, l10n),
                          ) ??
                          'No ${localizedPaymentFilterLabel(selectedFilter, l10n)} payments found',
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
