import 'dart:math' as math;

import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/discover/discover_search_models.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Parses a paginated `/v1/customer/search` JSON response into [SearchProductsResult].
SearchProductsResult parseProductsSearchPayload(
  Map dataMap, {
  required int fallbackPage,
  required int fallbackPerPage,
}) {
  final rawList = dataMap['data'];
  final products = <Product>[];
  if (rawList is List) {
    for (final item in rawList) {
      if (item is Map) {
        products.add(Product.fromServerJson(Map<String, dynamic>.from(item)));
      }
    }
  }

  final meta = dataMap['meta'] is Map ? dataMap['meta'] as Map : null;
  final currentPage = meta?['current_page'] is num
      ? (meta!['current_page'] as num).toInt()
      : fallbackPage;
  final lastPage = meta?['last_page'] is num
      ? (meta!['last_page'] as num).toInt()
      : 1;
  final perPageVal = meta?['per_page'] is num
      ? (meta!['per_page'] as num).toInt()
      : fallbackPerPage;
  final total = meta?['total'] is num
      ? (meta!['total'] as num).toInt()
      : products.length;

  return SearchProductsResult(
    success: true,
    products: products,
    currentPage: currentPage,
    lastPage: lastPage,
    perPage: perPageVal,
    total: total,
  );
}

/// Parses a paginated variant-first Discover search payload into [VariantSearchPage].
VariantSearchPage parseVariantSearchPage(
  Map<String, dynamic> root, {
  required int fallbackPage,
  required int fallbackPerPage,
}) {
  dynamic dataNode = root['data'];
  if (dataNode is Map &&
      dataNode['data'] is Map &&
      dataNode['data']['data'] is List) {
    dataNode = dataNode['data'];
  }

  List<dynamic> rawList = const [];
  Map<String, dynamic> meta = {};
  var currentPage = fallbackPage;
  var lastPage = fallbackPage;
  var perPage = fallbackPerPage;
  var total = 0;

  final rootMeta = root['meta'] is Map
      ? Map<String, dynamic>.from(root['meta'] as Map)
      : null;

  if (dataNode is Map) {
    final container = Map<String, dynamic>.from(dataNode);
    final listCandidate =
        container['data'] ?? container['items'] ?? container['results'];
    if (listCandidate is List) {
      rawList = listCandidate;
    }

    currentPage =
        _asIntValue(container['current_page'] ?? container['page']) ??
        fallbackPage;
    perPage =
        _asIntValue(container['per_page'] ?? container['limit']) ??
        fallbackPerPage;
    total =
        _asIntValue(container['total'] ?? container['count']) ?? rawList.length;
    lastPage =
        _asIntValue(container['last_page'] ?? container['total_pages']) ??
        (total > 0
            ? math.max(1, (total / math.max(perPage, 1)).ceil())
            : currentPage);
  } else if (dataNode is List) {
    rawList = dataNode;
    meta = rootMeta ?? const {};
    currentPage = _asIntValue(meta['current_page']) ?? fallbackPage;
    perPage = _asIntValue(meta['per_page']) ?? fallbackPerPage;
    total = _asIntValue(meta['total']) ?? rawList.length;
    lastPage =
        _asIntValue(meta['last_page']) ??
        (total > 0
            ? math.max(1, (total / math.max(perPage, 1)).ceil())
            : currentPage);
  } else {
    final listCandidate = root['items'] ?? root['results'];
    if (listCandidate is List) {
      rawList = listCandidate;
    }
    meta = rootMeta ?? const {};
    currentPage = _asIntValue(meta['current_page']) ?? fallbackPage;
    perPage = _asIntValue(meta['per_page']) ?? fallbackPerPage;
    total = _asIntValue(meta['total']) ?? rawList.length;
    lastPage =
        _asIntValue(meta['last_page']) ??
        (total > 0
            ? math.max(1, (total / math.max(perPage, 1)).ceil())
            : currentPage);
  }

  final items = <VariantSearchResult>[];
  for (final item in rawList) {
    if (item is Map) {
      final parsed = VariantSearchResult.fromJson(
        Map<String, dynamic>.from(item),
      );
      if (parsed.title.isNotEmpty && parsed.id.isNotEmpty) {
        items.add(parsed);
      }
    }
  }

  if (items.isEmpty && total == 0) {
    total = items.length;
  }

  return VariantSearchPage(
    success: true,
    items: items,
    currentPage: currentPage,
    lastPage: lastPage,
    perPage: perPage,
    total: total,
  );
}

/// Parses a `/v1/customer/variants/{id}` or legacy product detail envelope.
VariantDetailsResult parseVariantDetailsPayload(Map<String, dynamic> root) {
  final rawData = root['data'];
  final payload = rawData is Map
      ? Map<String, dynamic>.from(rawData)
      : <String, dynamic>{};

  // Flatten legacy product payloads (`data.variant` / `data.product` / `data.stock`).
  final merged = <String, dynamic>{};
  for (final key in ['variant', 'product', 'stock']) {
    final nested = payload[key];
    if (nested is Map) {
      merged.addAll(Map<String, dynamic>.from(nested));
    }
  }
  merged.addAll(payload);

  final parsed = VariantDetails.fromJson(merged);
  if (parsed.title.trim().isEmpty && parsed.id.isEmpty) {
    return const VariantDetailsResult(
      success: false,
      message: 'Variant details unavailable',
    );
  }
  return VariantDetailsResult(success: true, details: parsed);
}

/// Parses `/v1/customer/search/suggestions` response JSON into [SearchSuggestionsResult].
SearchSuggestionsResult parseSearchSuggestionsPayload(
  Map dataMap,
  String cleanQuery,
) {
  final payload = dataMap['data'] is Map ? dataMap['data'] as Map : dataMap;

  final products = <Product>[];
  if (payload['products'] is List) {
    for (final item in payload['products']) {
      if (item is Map) {
        products.add(Product.fromServerJson(Map<String, dynamic>.from(item)));
      }
    }
  }

  final brands = <BrandItem>[];
  if (payload['brands'] is List) {
    for (final item in payload['brands']) {
      if (item is Map) {
        brands.add(BrandItem.fromServerJson(Map<String, dynamic>.from(item)));
      }
    }
  }

  final categories = <CategoryItem>[];
  if (payload['categories'] is List) {
    for (final item in payload['categories']) {
      if (item is Map) {
        categories.add(
          CategoryItem.fromServerJson(Map<String, dynamic>.from(item)),
        );
      }
    }
  }

  return SearchSuggestionsResult(
    success: true,
    query: cleanQuery,
    products: products,
    brands: brands,
    categories: categories,
  );
}

int? _asIntValue(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  if (value == null) {
    return null;
  }
  return int.tryParse(value.toString());
}
