import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Result wrapper for full paginated search from `/api/v1/customer/search`.
class SearchProductsResult {
  /// Whether the search request succeeded.
  final bool success;

  /// Parsed product items for the requested page.
  final List<Product> products;

  /// Current 1-based page index returned by the server.
  final int currentPage;

  /// Total number of available pages.
  final int lastPage;

  /// Requested or server-enforced page size.
  final int perPage;

  /// Total matching results across all pages.
  final int total;

  /// Optional error or status message from the backend.
  final String? message;

  /// Creates a [SearchProductsResult].
  const SearchProductsResult({
    required this.success,
    required this.products,
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 20,
    this.total = 0,
    this.message,
  });

  /// Returns `true` when additional pages remain after [currentPage].
  bool get hasMore => currentPage < lastPage;

  @override
  String toString() =>
      'SearchProductsResult(success: $success, total: $total, page: $currentPage/$lastPage, items: ${products.length})';
}

/// Result wrapper for live as-you-type suggestions from `/api/v1/customer/search/suggestions`.
class SearchSuggestionsResult {
  /// Whether the suggestion query succeeded.
  final bool success;

  /// Normalized query text associated with these suggestions.
  final String query;

  /// Suggested products matching [query].
  final List<Product> products;

  /// Suggested brands matching [query].
  final List<BrandItem> brands;

  /// Suggested categories matching [query].
  final List<CategoryItem> categories;

  /// Creates a [SearchSuggestionsResult].
  const SearchSuggestionsResult({
    required this.success,
    required this.query,
    this.products = const [],
    this.brands = const [],
    this.categories = const [],
  });

  /// Returns `true` when all suggestion lists are empty.
  bool get isEmpty => products.isEmpty && brands.isEmpty && categories.isEmpty;

  /// Returns `true` when at least one suggestion group contains items.
  bool get isNotEmpty => !isEmpty;

  @override
  String toString() =>
      'SearchSuggestionsResult(query: "$query", products: ${products.length}, brands: ${brands.length}, categories: ${categories.length})';
}
