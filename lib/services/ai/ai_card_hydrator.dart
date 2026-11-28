import 'package:layatanahi_mobile/models/ai_models.dart';
import 'package:layatanahi_mobile/services/api_service.dart';

/// Manages bounded in-memory caching and batch hydration of AI chat entity cards.
///
/// Reduces redundant `POST /api/v1/customer/cards/batch` round-trips by caching
/// hydrated products, brands, categories, and branches across turns in a session.
class AiCardHydrator {
  /// Creates a hydrator that resolves requests using `_apiProvider`.
  AiCardHydrator(this._apiProvider);

  static const int _maxCardCacheEntries = 200;

  final ApiService Function() _apiProvider;

  final Map<int, HydratedProductCard> _productCache = {};
  final Map<int, HydratedBrandCard> _brandCache = {};
  final Map<int, HydratedCategoryCard> _categoryCache = {};
  final Map<int, HydratedBranchCard> _branchCache = {};

  /// Clears all cached entity cards (e.g., on logout or session reset).
  void clear() {
    _productCache.clear();
    _brandCache.clear();
    _categoryCache.clear();
    _branchCache.clear();
  }

  /// Stores hydrated [cards] in the bounded per-type in-memory caches.
  void cacheCards(BatchHydratedCards cards) {
    void putBounded<T>(Map<int, T> cache, int id, T value) {
      if (id <= 0) {
        return;
      }
      if (cache.length >= _maxCardCacheEntries && !cache.containsKey(id)) {
        cache.remove(cache.keys.first);
      }
      cache[id] = value;
    }

    for (final p in cards.products) {
      putBounded(_productCache, p.id, p);
    }
    for (final b in cards.brands) {
      putBounded(_brandCache, b.id, b);
    }
    for (final c in cards.categories) {
      putBounded(_categoryCache, c.id, c);
    }
    for (final br in cards.branches) {
      putBounded(_branchCache, br.id, br);
    }
  }

  /// Resolves cards using the in-memory cache first, batch-fetching missing IDs.
  Future<BatchHydratedCards> resolveCardsWithCache({
    List<EntityReference>? entities,
    GroupedEntityIds? groupedIds,
  }) async {
    final wantedProducts = <int>[];
    final wantedBrands = <int>[];
    final wantedCategories = <int>[];
    final wantedBranches = <int>[];

    if (entities != null) {
      for (final e in entities) {
        if (e.id <= 0) {
          continue;
        }
        switch (e.type) {
          case 'product':
            if (!wantedProducts.contains(e.id)) {
              wantedProducts.add(e.id);
            }
            break;
          case 'brand':
            if (!wantedBrands.contains(e.id)) {
              wantedBrands.add(e.id);
            }
            break;
          case 'category':
            if (!wantedCategories.contains(e.id)) {
              wantedCategories.add(e.id);
            }
            break;
          case 'branch':
            if (!wantedBranches.contains(e.id)) {
              wantedBranches.add(e.id);
            }
            break;
        }
      }
    }

    if (groupedIds != null) {
      for (final id in groupedIds.products) {
        if (!wantedProducts.contains(id)) {
          wantedProducts.add(id);
        }
      }
      for (final id in groupedIds.brands) {
        if (!wantedBrands.contains(id)) {
          wantedBrands.add(id);
        }
      }
      for (final id in groupedIds.categories) {
        if (!wantedCategories.contains(id)) {
          wantedCategories.add(id);
        }
      }
      for (final id in groupedIds.branches) {
        if (!wantedBranches.contains(id)) {
          wantedBranches.add(id);
        }
      }
    }

    final missingProducts =
        wantedProducts.where((id) => !_productCache.containsKey(id)).toList();
    final missingBrands =
        wantedBrands.where((id) => !_brandCache.containsKey(id)).toList();
    final missingCategories =
        wantedCategories.where((id) => !_categoryCache.containsKey(id)).toList();
    final missingBranches =
        wantedBranches.where((id) => !_branchCache.containsKey(id)).toList();

    if (missingProducts.isNotEmpty ||
        missingBrands.isNotEmpty ||
        missingCategories.isNotEmpty ||
        missingBranches.isNotEmpty) {
      final missingEntities = <EntityReference>[
        for (final id in missingProducts)
          EntityReference(type: 'product', id: id),
        for (final id in missingBrands) EntityReference(type: 'brand', id: id),
        for (final id in missingCategories)
          EntityReference(type: 'category', id: id),
        for (final id in missingBranches)
          EntityReference(type: 'branch', id: id),
      ];
      final missingGrouped = GroupedEntityIds(
        products: missingProducts,
        brands: missingBrands,
        categories: missingCategories,
        branches: missingBranches,
      );
      await batchHydrateCards(
        entities: missingEntities,
        groupedIds: missingGrouped,
      );
    }

    return BatchHydratedCards(
      products: [
        for (final id in wantedProducts)
          if (_productCache[id] != null) _productCache[id]!,
      ],
      brands: [
        for (final id in wantedBrands)
          if (_brandCache[id] != null) _brandCache[id]!,
      ],
      categories: [
        for (final id in wantedCategories)
          if (_categoryCache[id] != null) _categoryCache[id]!,
      ],
      branches: [
        for (final id in wantedBranches)
          if (_branchCache[id] != null) _branchCache[id]!,
      ],
    );
  }

  /// Fetches hydrated cards via `POST /api/v1/customer/cards/batch` and caches them.
  Future<BatchHydratedCards> batchHydrateCards({
    List<EntityReference>? entities,
    GroupedEntityIds? groupedIds,
  }) async {
    final payload = <String, dynamic>{};

    if (entities != null && entities.isNotEmpty) {
      payload['entities'] = entities.map((e) => e.toJson()).toList();
    }

    if (groupedIds != null && groupedIds.isNotEmpty) {
      if (groupedIds.products.isNotEmpty) {
        payload['products'] = groupedIds.products;
      }
      if (groupedIds.brands.isNotEmpty) {
        payload['brands'] = groupedIds.brands;
      }
      if (groupedIds.categories.isNotEmpty) {
        payload['categories'] = groupedIds.categories;
      }
      if (groupedIds.branches.isNotEmpty) {
        payload['branches'] = groupedIds.branches;
      }
    }

    if (payload.isEmpty) {
      return const BatchHydratedCards();
    }

    final response = await _apiProvider().post(
      '/v1/customer/cards/batch',
      body: payload,
      timeout: const Duration(seconds: 12),
    );

    if (response.isSuccess && response.data is Map) {
      final dataMap = response.data as Map;
      final content = dataMap['data'] is Map ? dataMap['data'] as Map : dataMap;
      final cards = BatchHydratedCards.fromJson(
        Map<String, dynamic>.from(content),
      );
      cacheCards(cards);
      return cards;
    }

    return const BatchHydratedCards();
  }
}
