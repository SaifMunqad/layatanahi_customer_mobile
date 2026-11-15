import 'dart:async';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/components/section_header.dart';
import 'package:layatanahi_mobile/components/variant_search_card.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/brand_products_page.dart';
import 'package:layatanahi_mobile/layouts/business_branch_page.dart';
import 'package:layatanahi_mobile/layouts/category_products_page.dart';
import 'package:layatanahi_mobile/layouts/product_detail_page.dart';
import 'package:layatanahi_mobile/layouts/variant_details_page.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/app_data_manager.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

/// Independent Discover Page Layout with real-time live suggestions and catalog search.
///
/// Features:
/// - As-You-Type suggestions from `/api/v1/customer/search/suggestions?q={query}` (products, brands, categories)
/// - Full paginated variant search from `/api/v1/customer/discover/search?search={query}`
/// - Distinct variant cards with aggregated AFN pricing and seller counts
/// - Variant detail screen with every seller/branch offering the variant
/// - Responsive grid, dark/light adaptive styling and pagination
class DiscoverLayout extends StatefulWidget {
  final Color brandColor;
  final FocusNode? searchFocusNode;

  const DiscoverLayout({
    super.key,
    this.brandColor = Colors.cyan,
    this.searchFocusNode,
  });

  @override
  State<DiscoverLayout> createState() => _DiscoverLayoutState();
}

class _DiscoverLayoutState extends State<DiscoverLayout> {
  late final TextEditingController _searchController;
  late final FocusNode _internalFocusNode;
  FocusNode get _effectiveFocusNode =>
      widget.searchFocusNode ?? _internalFocusNode;

  Timer? _debounceTimer;

  String _activeQuery = '';
  bool _hasSearched = false;
  bool _isLoadingSuggestions = false;
  bool _isLoadingResults = false;
  bool _isLoadingMore = false;

  SearchSuggestionsResult? _suggestionsResult;
  VariantSearchPage? _searchResults;
  String? _errorMessage;

  // Search filter & sort state
  String _selectedSort = 'latest'; // 'latest', 'price_asc', 'price_desc'
  bool _onlyAvailable = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _internalFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _internalFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    final query = val.trim();
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() {
        _activeQuery = '';
        _hasSearched = false;
        _suggestionsResult = null;
        _searchResults = null;
        _errorMessage = null;
        _isLoadingSuggestions = false;
        _isLoadingResults = false;
      });
      return;
    }

    setState(() {
      _activeQuery = query;
      _hasSearched = false;
      _isLoadingSuggestions = true;
    });

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      final res = await DiscoverSearchService.instance.fetchSuggestions(query);
      if (!mounted || _searchController.text.trim() != query) return;
      setState(() {
        _isLoadingSuggestions = false;
        _suggestionsResult = res;
      });
    });
  }

  Future<void> _performFullSearch(
    String query, {
    bool resetPagination = true,
  }) async {
    final clean = query.trim();
    if (clean.isEmpty) return;

    _effectiveFocusNode.unfocus();
    _debounceTimer?.cancel();

    setState(() {
      _activeQuery = clean;
      _hasSearched = true;
      _isLoadingResults = true;
      _errorMessage = null;
      _suggestionsResult = null;
      if (resetPagination) {
        _searchResults = null;
      }
    });

    final res = await DiscoverSearchService.instance.searchVariants(
      query: clean,
      sort: _selectedSort,
      available: _onlyAvailable ? true : null,
      page: 1,
    );

    if (!mounted) return;

    setState(() {
      _isLoadingResults = false;
      if (res.success) {
        _searchResults = res;
      } else {
        _errorMessage = res.message ?? 'Search failed. Please try again.';
      }
    });
  }

  Future<void> _loadMoreResults() async {
    if (_searchResults == null || !_searchResults!.hasMore || _isLoadingMore) {
      return;
    }

    setState(() => _isLoadingMore = true);

    final nextPage = _searchResults!.currentPage + 1;
    final res = await DiscoverSearchService.instance.searchVariants(
      query: _activeQuery,
      sort: _selectedSort,
      available: _onlyAvailable ? true : null,
      page: nextPage,
    );

    if (!mounted) return;

    setState(() {
      _isLoadingMore = false;
      if (res.success) {
        _searchResults = VariantSearchPage(
          success: true,
          items: [..._searchResults!.items, ...res.items],
          currentPage: res.currentPage,
          lastPage: res.lastPage,
          perPage: res.perPage,
          total: res.total,
        );
      }
    });
  }

  void _openVariantDetails(VariantSearchResult variant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VariantDetailsPage(
          variantId: variant.id,
          initialResult: variant,
          brandColor: widget.brandColor,
        ),
      ),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    _debounceTimer?.cancel();
    _effectiveFocusNode.unfocus();
    setState(() {
      _activeQuery = '';
      _hasSearched = false;
      _suggestionsResult = null;
      _searchResults = null;
      _errorMessage = null;
      _isLoadingSuggestions = false;
      _isLoadingResults = false;
    });
  }

  String _getSortLabel(String sort) {
    switch (sort) {
      case 'price_asc':
        return 'Price: Low to High';
      case 'price_desc':
        return 'Price: High to Low';
      case 'latest':
      default:
        return 'Latest';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ScrollToHideListener(
        onVisibilityChanged: (_) {},
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(
                title: l10n?.discoverTitle ?? 'Discover',
                brandColor: widget.brandColor,
                padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 10.0),
              ),
              Expanded(
                child: ListView(
                  padding: AppResponsive.padding(
                    context,
                    vertical: 8.0,
                    defaultHorizontal: 20.0,
                  ),
                  children: [
                    // Search Bar
                    _buildSearchBar(context, l10n, isDark),
                    const SizedBox(height: 16),

                    // Active view dispatch
                    if (_activeQuery.isNotEmpty && !_hasSearched)
                      _buildSuggestionsView(context, isDark, isRtl)
                    else if (_hasSearched)
                      _buildSearchResultsView(context, isDark, isRtl)
                    else
                      _buildDefaultDiscoverFeed(context, l10n, isDark),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    AppLocalizations? l10n,
    bool isDark,
  ) {
    return SearchBar(
      controller: _searchController,
      focusNode: _effectiveFocusNode,
      hintText:
          l10n?.searchDiscoverHint ??
          'Search products, businesses or brands...',
      leading: Icon(Icons.search, color: widget.brandColor),
      trailing: [
        if (_isLoadingSuggestions || _isLoadingResults)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12.0),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: widget.brandColor,
              ),
            ),
          )
        else if (_searchController.text.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 20),
            tooltip: 'Clear',
            onPressed: _clearSearch,
          ),
      ],
      elevation: const WidgetStatePropertyAll(1),
      backgroundColor: WidgetStatePropertyAll(
        isDark ? const Color(0xFF1E2630) : Colors.grey.shade100,
      ),
      onChanged: _onSearchChanged,
      onSubmitted: (val) => _performFullSearch(val),
    );
  }

  Widget _buildSuggestionsView(BuildContext context, bool isDark, bool isRtl) {
    final cardBg = isDark ? const Color(0xFF1B232D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2C394A) : Colors.grey.shade200;

    // Resolve matching verified business branches for live suggestions
    final matchingBranches =
        <({BusinessItem business, BusinessBranch branch})>[];
    final q = _activeQuery.toLowerCase().trim();
    if (q.isNotEmpty) {
      for (final b in AppDataManager.instance.businesses) {
        final bNameMatches =
            b.name.toLowerCase().contains(q) ||
            b.category.toLowerCase().contains(q);
        for (final br in b.branches) {
          if (bNameMatches ||
              br.name.toLowerCase().contains(q) ||
              br.address.toLowerCase().contains(q) ||
              (br.city != null && br.city!.toLowerCase().contains(q))) {
            matchingBranches.add((business: b, branch: br));
            if (matchingBranches.length >= 3) break;
          }
        }
        if (matchingBranches.length >= 3) break;
      }
    }

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // "Search for query" action row
            ListTile(
              dense: true,
              leading: Icon(
                Icons.search_rounded,
                color: widget.brandColor,
                size: 22,
              ),
              title: Text(
                'Search for "$_activeQuery"',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: widget.brandColor,
                  fontSize: 14,
                ),
              ),
              trailing: Icon(
                isRtl ? Icons.north_west_rounded : Icons.north_east_rounded,
                size: 18,
                color: Colors.grey,
              ),
              onTap: () => _performFullSearch(_activeQuery),
            ),
            const Divider(height: 1),

            // Matching Products
            if (_suggestionsResult != null &&
                _suggestionsResult!.products.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text(
                  'PRODUCTS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              ..._suggestionsResult!.products.take(4).map((p) {
                return ListTile(
                  dense: true,
                  leading: ProductImageThumbnail(
                    imageUrl: p.imageUrl,
                    width: 40,
                    height: 40,
                    borderRadius: 8,
                  ),
                  title: Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: p.brand.isNotEmpty
                      ? Text(
                          p.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.brandColor,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      : null,
                  trailing: const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Colors.grey,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: p,
                          brandColor: widget.brandColor,
                        ),
                      ),
                    );
                  },
                );
              }),
            ],

            // Matching Categories (Single-line cards: logo, name, and values in one line)
            if (_suggestionsResult != null &&
                _suggestionsResult!.categories.isNotEmpty) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text(
                  'CATEGORIES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Column(
                  children: _suggestionsResult!.categories.take(4).map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: CategorySearchTile(
                        category: cat,
                        brandColor: widget.brandColor,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CategoryProductsPage(
                                category: cat,
                                brandColor: widget.brandColor,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],

            // Matching Business Branches (Single-line cards: logo, name, and values in one line)
            if (matchingBranches.isNotEmpty) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text(
                  'BUSINESS BRANCHES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Column(
                  children: matchingBranches.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: BusinessBranchSearchTile(
                        branch: item.branch,
                        businessName: item.business.name,
                        brandColor: widget.brandColor,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BusinessBranchPage(
                                business: item.business,
                                branch: item.branch,
                                brandColor: widget.brandColor,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],

            // Matching Brands (Single-line cards: logo, name, and values in one line)
            if (_suggestionsResult != null &&
                _suggestionsResult!.brands.isNotEmpty) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text(
                  'BRANDS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Column(
                  children: _suggestionsResult!.brands.take(4).map((brand) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: BrandSearchTile(
                        brand: brand,
                        brandColor: widget.brandColor,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BrandProductsPage(
                                brand: brand,
                                brandColor: widget.brandColor,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResultsView(
    BuildContext context,
    bool isDark,
    bool isRtl,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filter bar & sort row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Sort menu
              PopupMenuButton<String>(
                initialValue: _selectedSort,
                tooltip: 'Sort Results',
                onSelected: (val) {
                  if (_selectedSort != val) {
                    setState(() => _selectedSort = val);
                    _performFullSearch(_activeQuery);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'latest', child: Text('Latest')),
                  const PopupMenuItem(
                    value: 'price_asc',
                    child: Text('Price: Low to High'),
                  ),
                  const PopupMenuItem(
                    value: 'price_desc',
                    child: Text('Price: High to Low'),
                  ),
                ],
                child: Chip(
                  avatar: const Icon(Icons.sort_rounded, size: 16),
                  label: Text(
                    _getSortLabel(_selectedSort),
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: _selectedSort != 'latest'
                      ? widget.brandColor.withValues(alpha: 0.18)
                      : (isDark
                            ? const Color(0xFF1E2630)
                            : Colors.grey.shade200),
                ),
              ),
              const SizedBox(width: 8),

              // In Stock Only Filter
              FilterChip(
                selected: _onlyAvailable,
                showCheckmark: true,
                avatar: const Icon(
                  Icons.verified_rounded,
                  size: 16,
                  color: Colors.green,
                ),
                label: const Text(
                  'In Stock Only',
                  style: TextStyle(fontSize: 12),
                ),
                selectedColor: widget.brandColor.withValues(alpha: 0.18),
                onSelected: (val) {
                  setState(() => _onlyAvailable = val);
                  _performFullSearch(_activeQuery);
                },
              ),
              const SizedBox(width: 8),

              // Clear Search Chip
              ActionChip(
                avatar: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text(
                  'Clear Search',
                  style: TextStyle(fontSize: 12),
                ),
                onPressed: _clearSearch,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Result count header
        if (_searchResults != null && !_isLoadingResults) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Results for "$_activeQuery"',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${_searchResults!.total} ${_searchResults!.total == 1 ? "item" : "items"}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
        ],

        // Loading state
        if (_isLoadingResults) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape = AppResponsive.isLandscape(context);
              final isTablet = AppResponsive.isTablet(context);
              final int crossAxisCount = switch ((isTablet, isLandscape)) {
                (true, true) => 4,
                (true, false) => 3,
                (false, true) => 3,
                (false, false) => 2,
              };
              const spacing = 8.0;
              final totalSpacing = spacing * (crossAxisCount - 1);
              final itemWidth =
                  (constraints.maxWidth - totalSpacing) / crossAxisCount;
              final itemHeight = itemWidth + 196.0;
              final childAspectRatio = itemWidth / itemHeight;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  childAspectRatio: childAspectRatio,
                ),
                itemCount: 4,
                itemBuilder: (_, _) =>
                    const ShimmerLoading(child: ProductCardSkeleton()),
              );
            },
          ),
        ] else if (_errorMessage != null) ...[
          // Error state
          Center(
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
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retry Search'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.brandColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _performFullSearch(_activeQuery),
                  ),
                ],
              ),
            ),
          ),
        ] else if (_searchResults != null && _searchResults!.items.isEmpty) ...[
          // Empty state
          Center(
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
                    'No products found for "$_activeQuery"',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Check your spelling or try more general terms',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: _clearSearch,
                    child: const Text('Back to Discover'),
                  ),
                ],
              ),
            ),
          ),
        ] else if (_searchResults != null &&
            _searchResults!.items.isNotEmpty) ...[
          // Responsive variant grid — one card per distinct product variant
          LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape = AppResponsive.isLandscape(context);
              final isTablet = AppResponsive.isTablet(context);
              final int crossAxisCount = switch ((isTablet, isLandscape)) {
                (true, true) => 4,
                (true, false) => 3,
                (false, true) => 3,
                (false, false) => 2,
              };

              const spacing = 8.0;
              final totalSpacing = spacing * (crossAxisCount - 1);
              final itemWidth =
                  (constraints.maxWidth - totalSpacing) / crossAxisCount;
              final itemHeight = itemWidth + 196.0;
              final childAspectRatio = itemWidth / itemHeight;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  childAspectRatio: childAspectRatio,
                ),
                itemCount: _searchResults!.items.length,
                itemBuilder: (context, index) {
                  final variant = _searchResults!.items[index];
                  return VariantSearchCard(
                    variant: variant,
                    brandColor: widget.brandColor,
                    onTap: () => _openVariantDetails(variant),
                    onViewOffers: () => _openVariantDetails(variant),
                  );
                },
              );
            },
          ),

          // Pagination / Load more
          if (_searchResults!.hasMore) ...[
            const SizedBox(height: 24),
            Center(
              child: _isLoadingMore
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: widget.brandColor,
                      ),
                    )
                  : OutlinedButton.icon(
                      icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                      label: const Text('Load More Products'),
                      onPressed: _loadMoreResults,
                    ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildDefaultDiscoverFeed(
    BuildContext context,
    AppLocalizations? l10n,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Featured Categories Carousel (matching main CategoryCard)
        SectionHeader(
          title: l10n?.tabCategories ?? 'Categories',
          padding: const EdgeInsets.only(bottom: 12),
        ),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount:
                (AppDataManager.instance.categories.isNotEmpty
                        ? AppDataManager.instance.categories
                        : CategoryItem.sampleCategories)
                    .length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final cat = (AppDataManager.instance.categories.isNotEmpty
                  ? AppDataManager.instance.categories
                  : CategoryItem.sampleCategories)[index];
              return SizedBox(
                width: 120, // 3:4 portrait shape
                child: CategoryCard(
                  category: cat,
                  brandColor: widget.brandColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoryProductsPage(
                          category: cat,
                          brandColor: widget.brandColor,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 28),

        // Verified Branches Section (matching main BusinessBranchCard)
        if (AppDataManager.instance.businesses.isNotEmpty) ...[
          SectionHeader(
            title: l10n?.branchLocations ?? 'Verified Store Branches',
            padding: const EdgeInsets.only(bottom: 12),
          ),
          ...AppDataManager.instance.businesses
              .expand((b) => b.branches.map((br) => (business: b, branch: br)))
              .take(3)
              .map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: BusinessBranchCard(
                    branch: item.branch,
                    business: item.business,
                    brandColor: widget.brandColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BusinessBranchPage(
                            business: item.business,
                            branch: item.branch,
                            brandColor: widget.brandColor,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}
