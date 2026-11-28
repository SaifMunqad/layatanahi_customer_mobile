import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/variant_search_card.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/variant_details_page.dart';
import 'package:layatanahi_mobile/models/product_query_params.dart';
import 'package:layatanahi_mobile/services/product_listing_controller.dart';
import 'package:layatanahi_mobile/widgets/catalog_filter_sheet.dart';
import 'package:layatanahi_mobile/widgets/fly_to_cart_animation.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Shared search input and sort/filter chip strip for Category, Business,
/// and Branch product listing pages.
class CatalogSearchAndFilterBar extends StatefulWidget {
  /// Controller whose query state drives search and filter actions.
  final ProductListingController controller;

  /// Brand accent color.
  final Color brandColor;

  /// Placeholder hint text inside the search field.
  final String searchHint;

  /// Whether to show the Category filter section inside the filter sheet.
  final bool showCategoryFilter;

  /// Creates a [CatalogSearchAndFilterBar].
  const CatalogSearchAndFilterBar({
    super.key,
    required this.controller,
    required this.brandColor,
    this.searchHint = 'Search products...',
    this.showCategoryFilter = true,
  });

  @override
  State<CatalogSearchAndFilterBar> createState() =>
      _CatalogSearchAndFilterBarState();
}

class _CatalogSearchAndFilterBarState extends State<CatalogSearchAndFilterBar> {
  late final TextEditingController _searchController;
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.query.search ?? '',
    );
    widget.controller.addListener(_syncFromController);
  }

  void _syncFromController() {
    final controllerText = widget.controller.query.search ?? '';
    if (!_focusNode.hasFocus &&
        controllerText.isEmpty &&
        _searchController.text.isNotEmpty) {
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFromController);
    _debounce?.cancel();
    _focusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchTextChanged(String text) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      widget.controller.setSearch(text);
    });
  }

  void _submitSearch(String text) {
    _debounce?.cancel();
    widget.controller.setSearch(text);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    widget.controller.setSearch('');
  }

  Future<void> _openFilterSheet() async {
    final selection = await showCatalogFilterBottomSheet(
      context: context,
      currentQuery: widget.controller.query,
      brandColor: widget.brandColor,
      showCategoryFilter: widget.showCategoryFilter,
    );
    if (selection == null || !mounted) return;
    await widget.controller.applyFilters(
      categoryId: selection.categoryId,
      clearCategoryId: widget.showCategoryFilter && selection.categoryId == null,
      brandId: selection.brandId,
      clearBrandId: selection.brandId == null,
      minPrice: selection.minPrice,
      clearMinPrice: selection.minPrice == null,
      maxPrice: selection.maxPrice,
      clearMaxPrice: selection.maxPrice == null,
      sort: selection.sort,
      available: selection.available,
      clearAvailable: selection.available == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final query = widget.controller.query;
        final hasFilters = query.hasActiveFilters(
          includeCategory: widget.showCategoryFilter,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchTextChanged,
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                hintText: widget.searchHint,
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: widget.brandColor,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: _clearSearch,
                      )
                    : null,
                filled: true,
                fillColor: fieldBg,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: widget.brandColor, width: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _QuickActionChip(
                    icon: Icons.tune_rounded,
                    label: 'Filters',
                    selected: hasFilters,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    onTap: _openFilterSheet,
                  ),
                  const SizedBox(width: 8),
                  _QuickActionChip(
                    label: 'Latest',
                    selected: query.sort == ProductSortOption.latest,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    onTap: () => widget.controller.applyFilters(
                      sort: ProductSortOption.latest,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _QuickActionChip(
                    label: 'Price: Low-High',
                    selected: query.sort == ProductSortOption.priceAsc,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    onTap: () => widget.controller.applyFilters(
                      sort: ProductSortOption.priceAsc,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _QuickActionChip(
                    label: 'Price: High-Low',
                    selected: query.sort == ProductSortOption.priceDesc,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    onTap: () => widget.controller.applyFilters(
                      sort: ProductSortOption.priceDesc,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _QuickActionChip(
                    label: 'In Stock',
                    selected: query.available == true,
                    brandColor: widget.brandColor,
                    isDark: isDark,
                    onTap: () => widget.controller.applyFilters(
                      available: query.available == true ? null : true,
                      clearAvailable: query.available == true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool selected;
  final Color brandColor;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickActionChip({
    this.icon,
    required this.label,
    required this.selected,
    required this.brandColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? brandColor.withValues(alpha: 0.16)
        : (isDark ? const Color(0xFF1B232D) : Colors.white);
    final border = selected
        ? brandColor
        : (isDark ? const Color(0xFF2C394A) : Colors.grey.shade300);
    final fg = selected
        ? brandColor
        : (isDark ? Colors.grey.shade200 : Colors.grey.shade800);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders the current [ProductListingController] state: loading skeleton,
/// error + retry, empty state, or responsive browse/search product grid plus
/// bottom infinite-scroll progress indicator.
class CatalogListingBody extends StatelessWidget {
  /// Controller supplying products or `scout_variants` search results.
  final ProductListingController controller;

  /// Brand accent color.
  final Color brandColor;

  /// Cart button key used by fly-to-cart animations.
  final GlobalKey cartKey;

  /// Whether category filters are editable on the hosting page.
  final bool showCategoryFilter;

  /// Title shown when no items match.
  final String emptyTitle;

  /// Subtitle shown when no items match.
  final String emptySubtitle;

  /// Grid spacing between product cards.
  final double spacing;

  /// Creates a [CatalogListingBody].
  const CatalogListingBody({
    super.key,
    required this.controller,
    required this.brandColor,
    required this.cartKey,
    this.showCategoryFilter = true,
    this.emptyTitle = 'No products found',
    this.emptySubtitle = 'Check back soon or adjust your search and filters.',
    this.spacing = 8.0,
  });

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading && controller.isEmpty) {
          return _buildLoadingSkeleton(context);
        }

        if (controller.errorMessage != null && controller.isEmpty) {
          return _buildErrorState(isDark);
        }

        if (controller.isEmpty) {
          return _buildEmptyState(isDark);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryHeader(isDark),
            const SizedBox(height: 10),
            _buildResponsiveGrid(context),
            if (controller.isLoadingMore)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: brandColor,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryHeader(bool isDark) {
    final showing = controller.itemCount;
    final total = controller.total > showing ? controller.total : showing;
    final modeLabel = controller.isVariantSearchMode
        ? '$showing of $total variants'
        : (total > showing
            ? 'Showing $showing of $total items'
            : 'Showing $showing items');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B232D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Text(
            modeLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            ),
          ),
          const Spacer(),
          Text(
            'All prices in AFN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: brandColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    final crossAxisCount = _crossAxisCount(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalSpacing = spacing * (crossAxisCount - 1);
        final itemWidth =
            (constraints.maxWidth - totalSpacing) / crossAxisCount;
        final itemHeight = itemWidth + 196.0;
        final childAspectRatio = itemWidth / itemHeight;

        return ShimmerLoading(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: crossAxisCount * 2,
            itemBuilder: (_, _) => const ProductCardSkeleton(),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B232D) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2C394A) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 44,
            color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          const Text(
            'Could not load products',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            controller.errorMessage ?? 'Please check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: brandColor,
              foregroundColor: Colors.white,
            ),
            onPressed: controller.refresh,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    final hasActiveQuery =
        controller.query.hasSearch ||
        controller.query.hasActiveFilters(
          includeCategory: showCategoryFilter,
        );

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
            const SizedBox(height: 14),
            Text(
              emptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            if (hasActiveQuery) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () {
                  controller.clearFilters(preserveCategory: !showCategoryFilter);
                  controller.setSearch('');
                },
                icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                label: const Text('Clear Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveGrid(BuildContext context) {
    final crossAxisCount = _crossAxisCount(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalSpacing = spacing * (crossAxisCount - 1);
        final itemWidth =
            (constraints.maxWidth - totalSpacing) / crossAxisCount;
        final itemHeight = itemWidth + 196.0;
        final childAspectRatio = itemWidth / itemHeight;

        if (controller.isVariantSearchMode) {
          final variants = controller.variants;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: variants.length,
            itemBuilder: (context, index) {
              final variant = variants[index];
              void openVariant() {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => VariantDetailsPage(
                      variantId: variant.id,
                      initialResult: variant,
                      brandColor: brandColor,
                      preferProductVariantEndpoint: true,
                    ),
                  ),
                );
              }

              return VariantSearchCard(
                variant: variant,
                brandColor: brandColor,
                onTap: openVariant,
                onViewOffers: openVariant,
              );
            },
          );
        }

        final products = controller.products;
        return ListenableBuilder(
          listenable: AppController.instance,
          builder: (context, _) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: childAspectRatio,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                final isInCart = AppController.instance.isInCart(product.id);

                return ProductCard(
                  product: product,
                  brandColor: brandColor,
                  isInCart: isInCart,
                  onViewProduct: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: product,
                          brandColor: brandColor,
                        ),
                      ),
                    );
                  },
                  onAddToCart: (btnCtx) {
                    final inCart = AppController.instance.isInCart(product.id);
                    if (!inCart) {
                      AppController.instance.addProductToCart(product);
                      flyProductToCart(
                        context: btnCtx,
                        product: product,
                        brandColor: brandColor,
                        targetKey: cartKey,
                      );
                    } else {
                      AppController.instance.removeProductFromCart(product.id);
                    }
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
