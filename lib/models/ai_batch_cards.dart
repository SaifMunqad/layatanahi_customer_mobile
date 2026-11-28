import 'package:layatanahi_mobile/models/ai_hydrated_cards.dart';

/// Collection of batch-resolved entity cards returned for an AI assistant turn.
class BatchHydratedCards {
  /// Resolved product cards.
  final List<HydratedProductCard> products;

  /// Resolved brand cards.
  final List<HydratedBrandCard> brands;

  /// Resolved category cards.
  final List<HydratedCategoryCard> categories;

  /// Resolved business branch cards.
  final List<HydratedBranchCard> branches;

  /// Creates a [BatchHydratedCards] collection.
  const BatchHydratedCards({
    this.products = const [],
    this.brands = const [],
    this.categories = const [],
    this.branches = const [],
  });

  /// Whether all card lists are empty.
  bool get isEmpty =>
      products.isEmpty &&
      brands.isEmpty &&
      categories.isEmpty &&
      branches.isEmpty;

  /// Whether at least one hydrated card is present.
  bool get isNotEmpty => !isEmpty;

  /// Total number of hydrated cards across all entity types.
  int get totalCards =>
      products.length + brands.length + categories.length + branches.length;

  /// Returns a merged [BatchHydratedCards] deduplicated by entity ID.
  BatchHydratedCards mergeWith(BatchHydratedCards other) {
    final seenProducts = <int>{};
    final mergedProducts = <HydratedProductCard>[];
    for (final p in [...products, ...other.products]) {
      if (p.id == 0 || seenProducts.add(p.id)) mergedProducts.add(p);
    }

    final seenBrands = <int>{};
    final mergedBrands = <HydratedBrandCard>[];
    for (final b in [...brands, ...other.brands]) {
      if (b.id == 0 || seenBrands.add(b.id)) mergedBrands.add(b);
    }

    final seenCategories = <int>{};
    final mergedCategories = <HydratedCategoryCard>[];
    for (final c in [...categories, ...other.categories]) {
      if (c.id == 0 || seenCategories.add(c.id)) mergedCategories.add(c);
    }

    final seenBranches = <int>{};
    final mergedBranches = <HydratedBranchCard>[];
    for (final br in [...branches, ...other.branches]) {
      if (br.id == 0 || seenBranches.add(br.id)) mergedBranches.add(br);
    }

    return BatchHydratedCards(
      products: mergedProducts,
      brands: mergedBrands,
      categories: mergedCategories,
      branches: mergedBranches,
    );
  }

  /// Parses a [BatchHydratedCards] object from JSON.
  factory BatchHydratedCards.fromJson(Map<String, dynamic> json) {
    final products = <HydratedProductCard>[];
    if (json['products'] is List) {
      for (final p in json['products'] as List) {
        if (p is Map) {
          products.add(
            HydratedProductCard.fromJson(Map<String, dynamic>.from(p)),
          );
        }
      }
    }

    final brands = <HydratedBrandCard>[];
    if (json['brands'] is List) {
      for (final b in json['brands'] as List) {
        if (b is Map) {
          brands.add(HydratedBrandCard.fromJson(Map<String, dynamic>.from(b)));
        }
      }
    }

    final categories = <HydratedCategoryCard>[];
    if (json['categories'] is List) {
      for (final c in json['categories'] as List) {
        if (c is Map) {
          categories.add(
            HydratedCategoryCard.fromJson(Map<String, dynamic>.from(c)),
          );
        }
      }
    }

    final branches = <HydratedBranchCard>[];
    if (json['branches'] is List) {
      for (final br in json['branches'] as List) {
        if (br is Map) {
          branches.add(
            HydratedBranchCard.fromJson(Map<String, dynamic>.from(br)),
          );
        }
      }
    }

    return BatchHydratedCards(
      products: products,
      brands: brands,
      categories: categories,
      branches: branches,
    );
  }
}

/// Parses inline card results embedded directly in a chatbot payload.
BatchHydratedCards parseAiDirectCards(Map<dynamic, dynamic> dataMap) {
  return BatchHydratedCards.fromJson({
    'products': dataMap['product_results'] ?? dataMap['products'] ?? const [],
    'brands': dataMap['brand_results'] ?? dataMap['brands'] ?? const [],
    'categories':
        dataMap['category_results'] ?? dataMap['categories'] ?? const [],
    'branches': dataMap['branch_results'] ?? dataMap['branches'] ?? const [],
  });
}
