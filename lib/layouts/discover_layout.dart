import 'dart:async';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/app_page_header.dart';
import 'package:layatanahi_mobile/components/app_responsive.dart';
import 'package:layatanahi_mobile/components/floating_cart_button.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/layouts/discover/discover_default_feed.dart';
import 'package:layatanahi_mobile/layouts/discover/discover_search_results_view.dart';
import 'package:layatanahi_mobile/layouts/discover/discover_suggestions_view.dart';
import 'package:layatanahi_mobile/layouts/variant_details_page.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/data_manager/tab_page_fetchers.dart';
import 'package:layatanahi_mobile/services/discover_search_service.dart';

/// Independent Discover Page Layout with real-time live suggestions and search.
///
/// Features:
/// - As-you-type suggestions from `/api/v1/customer/search/suggestions?q={query}`
/// - Full paginated variant search from `/api/v1/customer/discover/search`
/// - Distinct variant cards with aggregated AFN pricing and seller counts
/// - Variant detail navigation and responsive default category/branch feed
class DiscoverLayout extends StatefulWidget {
  /// Accent color applied across search highlights, chips, and cards.
  final Color brandColor;

  /// Optional external focus node allowing parent navigation to focus search.
  final FocusNode? searchFocusNode;

  /// Creates a [DiscoverLayout].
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

  String _selectedSort = 'latest';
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
      if (resetPagination) _searchResults = null;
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
        _errorMessage = sanitizeUserErrorMessage(
          res.message,
          fallback: 'Search failed. Please try again.',
        );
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
                    _buildSearchBar(l10n, isDark),
                    const SizedBox(height: 16),
                    if (_activeQuery.isNotEmpty && !_hasSearched)
                      DiscoverSuggestionsView(
                        activeQuery: _activeQuery,
                        suggestionsResult: _suggestionsResult,
                        brandColor: widget.brandColor,
                        isDark: isDark,
                        isRtl: isRtl,
                        onSearchSubmitted: _performFullSearch,
                      )
                    else if (_hasSearched)
                      DiscoverSearchResultsView(
                        activeQuery: _activeQuery,
                        selectedSort: _selectedSort,
                        onlyAvailable: _onlyAvailable,
                        isLoadingResults: _isLoadingResults,
                        isLoadingMore: _isLoadingMore,
                        searchResults: _searchResults,
                        errorMessage: _errorMessage,
                        brandColor: widget.brandColor,
                        isDark: isDark,
                        onSortChanged: (val) {
                          if (_selectedSort == val) return;
                          setState(() => _selectedSort = val);
                          _performFullSearch(_activeQuery);
                        },
                        onOnlyAvailableChanged: (val) {
                          setState(() => _onlyAvailable = val);
                          _performFullSearch(_activeQuery);
                        },
                        onRetry: () => _performFullSearch(_activeQuery),
                        onClear: _clearSearch,
                        onLoadMore: _loadMoreResults,
                        onOpenVariant: _openVariantDetails,
                      )
                    else
                      DiscoverDefaultFeed(brandColor: widget.brandColor),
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

  Widget _buildSearchBar(AppLocalizations? l10n, bool isDark) {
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
      onSubmitted: _performFullSearch,
    );
  }
}
