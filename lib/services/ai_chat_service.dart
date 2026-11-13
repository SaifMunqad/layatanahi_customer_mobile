import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/models/catalog.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Lightweight entity reference descriptor returned by AI Chatbot.
class EntityReference {
  final String type; // 'product', 'brand', 'category', 'branch'
  final int id;

  const EntityReference({required this.type, required this.id});

  factory EntityReference.fromJson(Map<String, dynamic> json) {
    return EntityReference(
      type: (json['type'] ?? '').toString().toLowerCase().trim(),
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'type': type, 'id': id};

  @override
  String toString() => 'EntityRef($type, #$id)';
}

/// Grouped entity IDs dictionary.
class GroupedEntityIds {
  final List<int> products;
  final List<int> brands;
  final List<int> categories;
  final List<int> branches;

  const GroupedEntityIds({
    this.products = const [],
    this.brands = const [],
    this.categories = const [],
    this.branches = const [],
  });

  factory GroupedEntityIds.fromJson(Map<String, dynamic> json) {
    List<int> parseList(dynamic val) {
      if (val is List) {
        return val
            .map((e) => e is num ? e.toInt() : int.tryParse(e.toString()) ?? 0)
            .where((id) => id > 0)
            .toList();
      }
      return const [];
    }

    return GroupedEntityIds(
      products: parseList(json['products']),
      brands: parseList(json['brands']),
      categories: parseList(json['categories']),
      branches: parseList(json['branches']),
    );
  }

  Map<String, dynamic> toJson() => {
        'products': products,
        'brands': brands,
        'categories': categories,
        'branches': branches,
      };

  bool get isEmpty =>
      products.isEmpty && brands.isEmpty && categories.isEmpty && branches.isEmpty;
  bool get isNotEmpty => !isEmpty;

  int get totalCount =>
      products.length + brands.length + categories.length + branches.length;
}

/// Fully hydrated product card model from batch card resolution.
class HydratedProductCard {
  final int id;
  final String name;
  final String? brand;
  final String? category;
  final String? model;
  final num price;
  final String currency;
  final bool available;
  final List<String> branches;
  final String? imageUrl;
  final String? url;
  final int? variantId;
  final String? encodedVariantId;
  final int? stocksCount;
  final int? totalQuantity;
  final List<VariantAttribute> attributes;

  const HydratedProductCard({
    required this.id,
    required this.name,
    this.brand,
    this.category,
    this.model,
    required this.price,
    this.currency = 'AFN',
    this.available = true,
    this.branches = const [],
    this.imageUrl,
    this.url,
    this.variantId,
    this.encodedVariantId,
    this.stocksCount,
    this.totalQuantity,
    this.attributes = const [],
  });

  /// Identifier accepted by [VariantDetailsPage].
  ///
  /// Prefers an explicit variant field from the API and falls back to the
  /// variant segment of [url] (e.g. `/discover/products/variant/MTE`).
  String? get variantIdentifier {
    final encoded = encodedVariantId?.trim();
    if (encoded != null && encoded.isNotEmpty) return encoded;

    if (variantId != null && variantId! > 0) return variantId.toString();

    return variantIdFromUrl(url);
  }

  /// Extracts the variant identifier from a relative or absolute URL.
  static String? variantIdFromUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;

    final trimmed = rawUrl.trim();
    final path = Uri.tryParse(trimmed)?.path ?? trimmed;
    final segments = path.split('/').where((s) => s.isNotEmpty).toList();

    for (var i = 0; i < segments.length - 1; i++) {
      if (segments[i] == 'variant' || segments[i] == 'variants') {
        return segments[i + 1];
      }
    }
    return null;
  }

  static String? cleanImageUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final idxHttps = raw.indexOf('https://');
    if (idxHttps > 0) return raw.substring(idxHttps);
    final idxHttp = raw.indexOf('http://', 7);
    if (idxHttp > 0) return raw.substring(idxHttp);
    return raw;
  }

  factory HydratedProductCard.fromJson(Map<String, dynamic> json) {
    final rawBranches = json['branches'];
    final List<String> branchList = [];
    if (rawBranches is List) {
      for (final b in rawBranches) {
        if (b != null) branchList.add(b.toString());
      }
    }

    final rawPrice = json['price'] ?? json['unit_price'] ?? 0;
    final numPrice = rawPrice is num ? rawPrice : num.tryParse(rawPrice.toString()) ?? 0;

    final rawVariantId =
        json['variant_id'] ?? json['product_variant_id'] ?? json['raw_variant_id'];
    final parsedVariantId = rawVariantId is num
        ? rawVariantId.toInt()
        : int.tryParse(rawVariantId?.toString() ?? '');

    final rawStockCount = json['stocks_count'] ?? json['sellers_count'];
    final parsedStockCount = rawStockCount is num
        ? rawStockCount.toInt()
        : int.tryParse(rawStockCount?.toString() ?? '');

    final rawTotalQuantity = json['total_quantity'] ?? json['available_quantity'];
    final parsedTotalQuantity = rawTotalQuantity is num
        ? rawTotalQuantity.toInt()
        : int.tryParse(rawTotalQuantity?.toString() ?? '');

    return HydratedProductCard(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : (json['stock_id'] is num
              ? (json['stock_id'] as num).toInt()
              : int.tryParse(json['id']?.toString() ?? json['stock_id']?.toString() ?? '') ?? 0),
      name: (json['name'] ?? json['product_name'] ?? 'Product').toString(),
      brand: json['brand']?.toString() ?? json['brand_name']?.toString(),
      category: json['category']?.toString() ?? json['category_name']?.toString(),
      model: json['model']?.toString() ?? json['product_variant_model']?.toString(),
      price: numPrice,
      currency: (json['currency'] ?? json['currency_code'] ?? 'AFN').toString(),
      available: json['available'] == true || (json['available_quantity'] != null && (json['available_quantity'] as num) > 0),
      branches: branchList,
      imageUrl: cleanImageUrl(json['image_url']?.toString() ?? json['image_path']?.toString() ?? json['image']?.toString()),
      url: json['url']?.toString(),
      variantId: parsedVariantId,
      encodedVariantId: json['encoded_variant_id']?.toString(),
      stocksCount: parsedStockCount ?? (branchList.isNotEmpty ? branchList.length : null),
      totalQuantity: parsedTotalQuantity,
      attributes: VariantAttribute.parseList(
        json['attributes'] ?? json['specifications'] ?? json['attributes_map'],
      ),
    );
  }

  /// Converts this hydrated card into the core [Product] model for UI components.
  Product toProduct() {
    final formattedPrice = price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );

    return Product(
      id: id.toString(),
      name: name,
      model: model ?? '',
      sellerBusiness: branches.isNotEmpty ? branches.first : 'Layatanahi Store',
      brand: brand ?? '',
      price: '$formattedPrice $currency',
      imageUrl: imageUrl,
      category: category ?? 'Electronics',
      description: '',
      stockId: id,
      encodedStockId: id.toString(),
      availableQuantity: available ? 10 : 0,
    );
  }
}

/// Fully hydrated brand card model from batch card resolution.
class HydratedBrandCard {
  final int id;
  final String name;
  final String? logoUrl;
  final String? url;

  const HydratedBrandCard({
    required this.id,
    required this.name,
    this.logoUrl,
    this.url,
  });

  factory HydratedBrandCard.fromJson(Map<String, dynamic> json) {
    return HydratedBrandCard(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? 'Brand').toString(),
      logoUrl: HydratedProductCard.cleanImageUrl(json['logo_url']?.toString() ?? json['image']?.toString()),
      url: json['url']?.toString(),
    );
  }

  BrandItem toBrandItem() {
    return BrandItem(
      id: id.toString(),
      name: name,
      tag: 'Official Brand',
      country: 'Global',
      countryFlag: '🌐',
      website: url ?? '',
      icon: Icons.verified_rounded,
      description: 'Official verified brand on Layatanahi.',
    );
  }
}

/// Fully hydrated category card model from batch card resolution.
class HydratedCategoryCard {
  final int id;
  final String name;
  final String? parent;
  final String? imageUrl;
  final String? url;

  const HydratedCategoryCard({
    required this.id,
    required this.name,
    this.parent,
    this.imageUrl,
    this.url,
  });

  factory HydratedCategoryCard.fromJson(Map<String, dynamic> json) {
    return HydratedCategoryCard(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? 'Category').toString(),
      parent: json['parent']?.toString(),
      imageUrl: HydratedProductCard.cleanImageUrl(json['image_url']?.toString() ?? json['image']?.toString()),
      url: json['url']?.toString(),
    );
  }

  CategoryItem toCategoryItem() {
    return CategoryItem(
      id: id.toString(),
      title: name,
      count: 'Explore items',
      imageUrl: imageUrl,
    );
  }
}

/// Fully hydrated branch card model from batch card resolution.
class HydratedBranchCard {
  final int id;
  final String name;
  final String address;
  final String? businessName;
  final String? phone;
  final String? imageUrl;
  final String? url;

  const HydratedBranchCard({
    required this.id,
    required this.name,
    required this.address,
    this.businessName,
    this.phone,
    this.imageUrl,
    this.url,
  });

  factory HydratedBranchCard.fromJson(Map<String, dynamic> json) {
    return HydratedBranchCard(
      id: json['id'] is num ? (json['id'] as num).toInt() : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? json['branch_name'] ?? 'Store Branch').toString(),
      address: (json['address'] ?? '').toString(),
      businessName: json['business_name']?.toString(),
      phone: json['phone']?.toString(),
      imageUrl: HydratedProductCard.cleanImageUrl(json['image_url']?.toString()),
      url: json['url']?.toString(),
    );
  }

  BusinessBranch toBusinessBranch() {
    return BusinessBranch(
      id: id.toString(),
      name: name,
      address: address.isNotEmpty ? address : 'Central City, Afghanistan',
      phone: phone ?? '',
      workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
      city: address.contains(',') ? address.split(',').last.trim() : 'Kabul',
    );
  }

  BusinessItem toBusinessItem() {
    final bName = businessName ?? (name.isNotEmpty ? name : 'Verified Business');
    return BusinessItem(
      id: 'biz_$id',
      name: bName,
      category: 'Official Merchant',
      address: address.isNotEmpty ? address : 'Central City, Afghanistan',
      city: address.contains(',') ? address.split(',').last.trim() : 'Kabul',
      icon: Icons.storefront_rounded,
      logoUrl: imageUrl,
      coverUrl: imageUrl,
      website: url ?? '',
      phone: phone ?? '',
      whatsapp: phone ?? '',
      description: 'Official partner and branch on Layatanahi.',
      isVerified: true,
      branches: [toBusinessBranch()],
    );
  }
}

/// Collection of batch resolved entity cards.
class BatchHydratedCards {
  final List<HydratedProductCard> products;
  final List<HydratedBrandCard> brands;
  final List<HydratedCategoryCard> categories;
  final List<HydratedBranchCard> branches;

  const BatchHydratedCards({
    this.products = const [],
    this.brands = const [],
    this.categories = const [],
    this.branches = const [],
  });

  bool get isEmpty =>
      products.isEmpty && brands.isEmpty && categories.isEmpty && branches.isEmpty;
  bool get isNotEmpty => !isEmpty;

  int get totalCards =>
      products.length + brands.length + categories.length + branches.length;

  factory BatchHydratedCards.fromJson(Map<String, dynamic> json) {
    final List<HydratedProductCard> products = [];
    if (json['products'] is List) {
      for (final p in json['products']) {
        if (p is Map) products.add(HydratedProductCard.fromJson(Map<String, dynamic>.from(p)));
      }
    }

    final List<HydratedBrandCard> brands = [];
    if (json['brands'] is List) {
      for (final b in json['brands']) {
        if (b is Map) brands.add(HydratedBrandCard.fromJson(Map<String, dynamic>.from(b)));
      }
    }

    final List<HydratedCategoryCard> categories = [];
    if (json['categories'] is List) {
      for (final c in json['categories']) {
        if (c is Map) categories.add(HydratedCategoryCard.fromJson(Map<String, dynamic>.from(c)));
      }
    }

    final List<HydratedBranchCard> branches = [];
    if (json['branches'] is List) {
      for (final br in json['branches']) {
        if (br is Map) branches.add(HydratedBranchCard.fromJson(Map<String, dynamic>.from(br)));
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

/// Complete response from AI Chatbot message endpoint.
class AiChatResponse {
  final bool success;
  final String message;
  final List<String> suggestions;
  final List<EntityReference> entities;
  final GroupedEntityIds entityIds;
  final BatchHydratedCards cards;
  final String? sessionUuid;
  final String? errorMessage;

  const AiChatResponse({
    required this.success,
    required this.message,
    this.suggestions = const [],
    this.entities = const [],
    this.entityIds = const GroupedEntityIds(),
    this.cards = const BatchHydratedCards(),
    this.sessionUuid,
    this.errorMessage,
  });

  @override
  String toString() =>
      'AiChatResponse(success: $success, cards: ${cards.totalCards}, suggestions: ${suggestions.length})';
}

/// Core service managing customer AI chatbot conversations and batch card hydration.
class AiChatService {
  AiChatService._();
  static final AiChatService instance = AiChatService._();

  ApiService _api = ApiService.instance;

  @visibleForTesting
  void setApiForTesting(ApiService api) {
    _api = api;
  }

  String? _activeSessionUuid;
  String? get activeSessionUuid => _activeSessionUuid;

  void setActiveSessionUuid(String? uuid) {
    _activeSessionUuid = uuid;
  }

  /// Sends a customer query to `/api/v1/customer/chatbot/message`.
  ///
  /// Automatically parses lightweight entity descriptors (`entities`, `entity_ids`)
  /// and backward-compatible direct cards (`product_results`, etc.).
  /// If entity references are present without populated results, resolves them
  /// via the ultra-fast `/api/v1/customer/cards/batch` endpoint.
  Future<AiChatResponse> sendMessage(String text, {String? sessionUuid}) async {
    final clean = text.trim();
    if (clean.isEmpty) {
      return const AiChatResponse(
        success: false,
        message: '',
        errorMessage: 'Message cannot be empty',
      );
    }

    final effectiveSessionUuid = sessionUuid ?? _activeSessionUuid;

    final payload = <String, dynamic>{
      'message': clean,
    };
    if (effectiveSessionUuid != null && effectiveSessionUuid.isNotEmpty) {
      payload['session_uuid'] = effectiveSessionUuid;
    }

    final response = await _api.post(
      '/v1/customer/chatbot/message',
      body: payload,
      timeout: const Duration(seconds: 25),
    );

    if (response.isSuccess && response.data is Map) {
      final dataMap = response.data as Map;

      final messageText = (dataMap['message'] ?? '').toString();
      final newSessionUuid = dataMap['session_uuid']?.toString();
      if (newSessionUuid != null && newSessionUuid.isNotEmpty) {
        _activeSessionUuid = newSessionUuid;
      }

      // 1. Suggestions
      final List<String> suggestions = [];
      if (dataMap['suggestions'] is List) {
        for (final s in dataMap['suggestions']) {
          if (s != null && s.toString().trim().isNotEmpty) {
            suggestions.add(s.toString().trim());
          }
        }
      }

      // 2. Lightweight Entities
      final List<EntityReference> entities = [];
      if (dataMap['entities'] is List) {
        for (final e in dataMap['entities']) {
          if (e is Map) {
            entities.add(EntityReference.fromJson(Map<String, dynamic>.from(e)));
          }
        }
      }

      // 3. Grouped Entity IDs
      final entityIds = dataMap['entity_ids'] is Map
          ? GroupedEntityIds.fromJson(Map<String, dynamic>.from(dataMap['entity_ids']))
          : const GroupedEntityIds();

      // 4. Check for direct backward-compatible results
      BatchHydratedCards cards = BatchHydratedCards.fromJson({
        'products': dataMap['product_results'] ?? [],
        'brands': dataMap['brand_results'] ?? [],
        'categories': dataMap['category_results'] ?? [],
        'branches': dataMap['branch_results'] ?? [],
      });

      // 5. If cards are empty but entities or entity_ids exist, batch hydrate them!
      if (cards.isEmpty && (entities.isNotEmpty || entityIds.isNotEmpty)) {
        cards = await batchHydrateCards(entities: entities, groupedIds: entityIds);
      }

      return AiChatResponse(
        success: true,
        message: messageText,
        suggestions: suggestions,
        entities: entities,
        entityIds: entityIds,
        cards: cards,
        sessionUuid: _activeSessionUuid,
      );
    }

    return AiChatResponse(
      success: false,
      message: '',
      errorMessage: response.message ?? 'Failed to communicate with AI Assistant',
    );
  }

  /// Ultra-fast batch card hydration endpoint: `POST /api/v1/customer/cards/batch`.
  ///
  /// Resolves products, brands, categories, and branches with eager loading in a single network round-trip.
  Future<BatchHydratedCards> batchHydrateCards({
    List<EntityReference>? entities,
    GroupedEntityIds? groupedIds,
  }) async {
    final payload = <String, dynamic>{};

    if (entities != null && entities.isNotEmpty) {
      payload['entities'] = entities.map((e) => e.toJson()).toList();
    }

    if (groupedIds != null && groupedIds.isNotEmpty) {
      if (groupedIds.products.isNotEmpty) payload['products'] = groupedIds.products;
      if (groupedIds.brands.isNotEmpty) payload['brands'] = groupedIds.brands;
      if (groupedIds.categories.isNotEmpty) payload['categories'] = groupedIds.categories;
      if (groupedIds.branches.isNotEmpty) payload['branches'] = groupedIds.branches;
    }

    if (payload.isEmpty) {
      return const BatchHydratedCards();
    }

    final response = await _api.post(
      '/v1/customer/cards/batch',
      body: payload,
      timeout: const Duration(seconds: 12),
    );

    if (response.isSuccess && response.data is Map) {
      final dataMap = response.data as Map;
      final content = dataMap['data'] is Map ? dataMap['data'] as Map : dataMap;
      return BatchHydratedCards.fromJson(Map<String, dynamic>.from(content));
    }

    return const BatchHydratedCards();
  }

  /// Clears chat history on backend and resets session UUID.
  Future<bool> clearHistory() async {
    _activeSessionUuid = null;
    try {
      final res = await _api.post('/v1/customer/chatbot/clear-history');
      return res.isSuccess;
    } catch (_) {
      return false;
    }
  }
}
