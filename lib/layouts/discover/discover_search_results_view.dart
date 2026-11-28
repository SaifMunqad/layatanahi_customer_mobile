import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/variant_search_card.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Displays sort/availability controls, result counts, loading skeletons,
/// error/empty states, and the paginated variant search results grid.
class DiscoverSearchResultsView extends StatelessWidget {
  /// Trimmed search query used for headings and empty states.
  final String activeQuery;

  /// Selected sort key (`latest`, `price_asc`, or `price_desc`).
  final String selectedSort;

  /// Whether results are filtered to in-stock variants only.
  final bool onlyAvailable;

  /// Whether the initial search request is running.
  final bool isLoadingResults;

  /// Whether the next page is currently loading.
  final bool isLoadingMore;

  /// Paginated variant search result payload, if loaded.
  final VariantSearchPage? searchResults;

  /// Optional error message when the search call failed.
  final String? errorMessage;

  /// Accent color for active filter chips and buttons.
  final Color brandColor;

  /// Whether dark mode surfaces should be used.
  final bool isDark;

  /// Callback invoked when the sort option changes.
  final ValueChanged<String> onSortChanged;

  /// Callback invoked when toggling the in-stock filter.
  final ValueChanged<bool> onOnlyAvailableChanged;

  /// Callback invoked to retry the current query after an error.
  final VoidCallback onRetry;

  /// Callback invoked to clear search state and return to the discover feed.
  final VoidCallback onClear;

  /// Callback invoked when loading the next page of search results.
  final VoidCallback onLoadMore;

  /// Callback invoked when tapping a variant card or its offers button.
  final ValueChanged<VariantSearchResult> onOpenVariant;

  /// Creates a [DiscoverSearchResultsView].
  const DiscoverSearchResultsView({
    super.key,
    required this.activeQuery,
    required this.selectedSort,
    required this.onlyAvailable,
    required this.isLoadingResults,
    required this.isLoadingMore,
    required this.searchResults,
    required this.errorMessage,
    required this.brandColor,
    required this.isDark,
    required this.onSortChanged,
    required this.onOnlyAvailableChanged,
    required this.onRetry,
    required this.onClear,
    required this.onLoadMore,
    required this.onOpenVariant,
  });

  String _sortLabel(String sort) {
    return switch (sort) {
      'price_asc' => 'Price: Low to High',
      'price_desc' => 'Price: High to Low',
      _ => 'Latest',
    };
  }

  int _crossAxisCount(BuildContext context) {
    final isLandscape = AppResponsive.isLandscape(context);
    final isTablet = AppResponsive.isTablet(context);
    return switch ((isTablet, isLandscape)) {
      (true, true) => 4,
      (true, false) => 3,
      (false, true) => 3,
      (false, false) => 2,
    };
  }

  double _gridAspectRatio(BuildContext context, BoxConstraints constraints) {
    final cols = _crossAxisCount(context);
    const spacing = 8.0;
    final totalSpacing = spacing * (cols - 1);
    final itemWidth = (constraints.maxWidth - totalSpacing) / cols;
    final itemHeight = itemWidth + 196.0;
    return itemWidth / itemHeight;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilterBar(),
        const SizedBox(height: 16),
        if (searchResults != null && !isLoadingResults) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Results for "$activeQuery"',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${searchResults!.total} ${searchResults!.total == 1 ? "item" : "items"}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
        if (isLoadingResults)
          _buildLoadingGrid()
        else if (errorMessage != null)
          _buildErrorState()
        else if (searchResults != null && searchResults!.items.isEmpty)
          _buildEmptyState()
        else if (searchResults != null && searchResults!.items.isNotEmpty)
          _buildResultsGrid(),
      ],
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          PopupMenuButton<String>(
            initialValue: selectedSort,
            tooltip: 'Sort Results',
            onSelected: onSortChanged,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'latest', child: Text('Latest')),
              PopupMenuItem(
                value: 'price_asc',
                child: Text('Price: Low to High'),
              ),
              PopupMenuItem(
                value: 'price_desc',
                child: Text('Price: High to Low'),
              ),
            ],
            child: Chip(
              avatar: const Icon(Icons.sort_rounded, size: 16),
              label: Text(
                _sortLabel(selectedSort),
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: selectedSort != 'latest'
                  ? brandColor.withValues(alpha: 0.18)
                  : (isDark ? const Color(0xFF1E2630) : Colors.grey.shade200),
            ),
          ),
          const SizedBox(width: 8),
          FilterChip(
            selected: onlyAvailable,
            showCheckmark: true,
            avatar: const Icon(
              Icons.verified_rounded,
              size: 16,
              color: Colors.green,
            ),
            label: const Text('In Stock Only', style: TextStyle(fontSize: 12)),
            selectedColor: brandColor.withValues(alpha: 0.18),
            onSelected: onOnlyAvailableChanged,
          ),
          const SizedBox(width: 8),
          ActionChip(
            avatar: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Clear Search', style: TextStyle(fontSize: 12)),
            onPressed: onClear,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingGrid() {
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _crossAxisCount(context),
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
          childAspectRatio: _gridAspectRatio(context, constraints),
        ),
        itemCount: 4,
        itemBuilder: (_, _) =>
            const ShimmerLoading(child: ProductCardSkeleton()),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 54,
              color: Colors.orange.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry Search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brandColor,
                foregroundColor: Colors.white,
              ),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48.0),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'No products found for "$activeQuery"',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              'Check your spelling or try more general terms',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onClear,
              child: const Text('Back to Discover'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsGrid() {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _crossAxisCount(context),
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 8.0,
              childAspectRatio: _gridAspectRatio(context, constraints),
            ),
            itemCount: searchResults!.items.length,
            itemBuilder: (context, index) {
              final variant = searchResults!.items[index];
              return VariantSearchCard(
                variant: variant,
                brandColor: brandColor,
                onTap: () => onOpenVariant(variant),
                onViewOffers: () => onOpenVariant(variant),
              );
            },
          ),
        ),
        if (searchResults!.hasMore) ...[
          const SizedBox(height: 24),
          Center(
            child: isLoadingMore
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: brandColor,
                    ),
                  )
                : OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                    label: const Text('Load More Products'),
                    onPressed: onLoadMore,
                  ),
          ),
        ],
      ],
    );
  }
}
