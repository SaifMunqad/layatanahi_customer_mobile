import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/brand_card.dart';
import 'package:layatanahi_mobile/components/business_card.dart';
import 'package:layatanahi_mobile/components/category_card.dart';
import 'package:layatanahi_mobile/layouts/app_controller.dart';
import 'package:layatanahi_mobile/services/api_service.dart';
import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';
import 'package:layatanahi_mobile/widgets/product_card.dart';

/// Centralized manager for synchronizing, caching, and serving application data
/// from the local Laravel backend (Docker test environment) to the mobile app.
class AppDataManager extends ChangeNotifier {
  AppDataManager._();
  static final AppDataManager instance = AppDataManager._();

  List<Product> _products = [];
  List<CategoryItem> _categories = [];
  List<BrandItem> _brands = [];
  List<BusinessItem> _businesses = [];
  List<Map<String, dynamic>> _banners = [];
  List<Map<String, dynamic>> _orders = [];

  bool _isLoading = false;
  bool _hasAttemptedSync = false;
  String? _syncError;
  DateTime? _lastSyncTime;

  List<Product> get products => _products;
  List<CategoryItem> get categories => _categories;
  List<BrandItem> get brands => _brands;
  List<BusinessItem> get businesses => _businesses;
  List<Map<String, dynamic>> get banners => _banners;
  List<Map<String, dynamic>> get orders => _orders;
  bool get isLoading => _isLoading;
  bool get hasAttemptedSync => _hasAttemptedSync;
  String? get syncError => _syncError;
  DateTime? get lastSyncTime => _lastSyncTime;

  /// Sets test data for widget and integration testing without network calls.
  void setTestData({
    List<Product>? products,
    List<CategoryItem>? categories,
    List<BrandItem>? brands,
    List<BusinessItem>? businesses,
  }) {
    if (products != null) _products = List<Product>.from(products);
    if (categories != null) _categories = List<CategoryItem>.from(categories);
    if (brands != null) _brands = List<BrandItem>.from(brands);
    if (businesses != null) _businesses = List<BusinessItem>.from(businesses);
    notifyListeners();
  }

  /// Clears user-specific session data (such as orders) upon sign-out.
  void clearUserSessionData() {
    _orders = [];
    notifyListeners();
  }

  /// Clears cache for a specific product and evicts its cached photos, then updates listeners.
  Future<void> clearProductCache(Product product) async {
    _products.removeWhere((p) => p.id == product.id || (product.stockId != null && p.stockId == product.stockId));
    await AppDatabase.instance.clearCachedProduct(product.id);
    for (final img in product.allImages) {
      await AppImageCacheService.instance.evictUrl(img);
    }
    notifyListeners();
  }

  /// Clears all product cache in memory, SQLite, and disk image cache, then re-fetches from backend.
  Future<void> clearProductsCache() async {
    _products.clear();
    await AppDatabase.instance.clearCachedProducts();
    await AppImageCacheService.instance.clearAll();
    notifyListeners();
    await syncFromBackend();
  }

  /// Loads initial cached data from SQLite immediately so the UI is instantaneous,
  /// then asynchronously initiates synchronization with the backend server.
  Future<void> initAndSync() async {
    await loadFromLocalCache();
    await syncFromBackend();
  }

  /// Loads data from the local SQLite cache for the active user & language partition.
  Future<void> loadFromLocalCache() async {
    try {
      final cachedProds = await AppDatabase.instance.getCachedProducts();
      if (cachedProds.isNotEmpty) {
        // Filter out any legacy mock product IDs (p1, p2, etc.)
        _products = cachedProds
            .map(Product.fromDbMap)
            .where((p) => !p.id.startsWith('p'))
            .toList();
      }

      final cachedCats = await AppDatabase.instance.getCachedCategories();
      if (cachedCats.isNotEmpty) {
        _categories = cachedCats.map(CategoryItem.fromDbMap).toList();
      }

      final cachedBrands = await AppDatabase.instance.getCachedBrands();
      if (cachedBrands.isNotEmpty) {
        _brands = cachedBrands.map((b) => BrandItem(
              id: b['id']?.toString() ?? '',
              name: b['name']?.toString() ?? '',
              tag: b['category']?.toString() ?? 'Brand',
              country: 'Global',
              countryFlag: '🌐',
              website: '',
              icon: Icons.verified_rounded,
              description: 'Official brand on Layatanahi',
            )).toList();
      }

      final cachedBusinesses = await AppDatabase.instance.getCachedBusinesses();
      if (cachedBusinesses.isNotEmpty) {
        _businesses = cachedBusinesses.map((b) {
          final id = b['id']?.toString() ?? '';
          final name = b['name']?.toString() ?? 'Business';
          final address = b['address']?.toString() ?? 'Central City, Afghanistan';
          final phone = b['phone']?.toString() ?? '';
          final whatsapp = b['whatsapp']?.toString() ?? phone;

          List<BusinessBranch> parsedBranches = [];
          final rawBranchesJson = b['branches_json']?.toString() ?? '';
          if (rawBranchesJson.isNotEmpty) {
            try {
              final decoded = jsonDecode(rawBranchesJson);
              final rawMaps = BusinessItem.extractBranchMaps(decoded);
              parsedBranches = rawMaps
                  .map(
                    (br) => BusinessBranch.fromMap(
                      br,
                      fallbackBusinessName: name,
                      fallbackAddress: address,
                      fallbackPhone: phone,
                      fallbackWhatsapp: whatsapp,
                      fallbackCity: 'Kabul',
                    ),
                  )
                  .toList();
            } catch (_) {}
          }

          if (parsedBranches.isEmpty) {
            parsedBranches = [
              BusinessBranch(
                id: id.isNotEmpty ? 'fallback_$id' : 'fallback_main',
                name: '$name - Main Branch',
                address: '$address, Kabul',
                phone: phone,
                whatsapp: whatsapp.isNotEmpty ? whatsapp : null,
                workingHours: 'Sat - Thu: 8:30 AM - 7:00 PM',
                city: 'Kabul',
              ),
            ];
          }

          return BusinessItem(
            id: id,
            name: name,
            category: b['category']?.toString() ?? 'Official Merchant',
            address: address,
            city: 'Kabul',
            icon: Icons.storefront_rounded,
            logoUrl: b['avatar_url']?.toString(),
            coverUrl: b['cover_url']?.toString(),
            website: b['website']?.toString() ?? '',
            phone: phone,
            whatsapp: whatsapp,
            description: b['description']?.toString() ?? '',
            isVerified: b['verified'] == 1,
            branches: parsedBranches,
          );
        }).toList();
      }

      final cachedOrders = await AppDatabase.instance.getCachedOrders();
      if (cachedOrders.isNotEmpty) {
        _orders = cachedOrders;
      }

      notifyListeners();
    } catch (_) {}
  }

  /// Synchronizes data from the Laravel backend.
  Future<bool> syncFromBackend() async {
    _isLoading = true;
    _syncError = null;
    notifyListeners();

    bool hasAnySuccess = false;

    try {
      // 1. Fetch Home Feed (/v1/customer/home)
      try {
        final homeRes = await ApiService.instance.get('/v1/customer/home');
        if (homeRes.isSuccess && homeRes.data is Map) {
          hasAnySuccess = true;
          final data = homeRes.data['data'] as Map<String, dynamic>? ?? {};

          // Categories
          if (data['categories'] is List) {
            final catsList = (data['categories'] as List)
                .whereType<Map<String, dynamic>>()
                .map(CategoryItem.fromServerJson)
                .toList();
            if (catsList.isNotEmpty) {
              _categories = catsList;
              await AppDatabase.instance.cacheCategories(catsList.map((c) => c.toDbMap()).toList());
              // Pre-cache category cover photos into device disk storage in background
              for (final c in catsList) {
                if (c.imageUrl != null && c.imageUrl!.isNotEmpty) {
                  unawaited(AppImageCacheService.instance.getOrFetchImageFile(c.imageUrl!));
                }
              }
            }
          }

          // Banners
          if (data['banners'] is List) {
            _banners = (data['banners'] as List).whereType<Map<String, dynamic>>().toList();
          }

          // Featured Products
          if (data['featured_products'] is List) {
            final prodsList = (data['featured_products'] as List)
                .whereType<Map<String, dynamic>>()
                .map(Product.fromServerJson)
                .toList();
            if (prodsList.isNotEmpty) {
              _products = prodsList;
              // Cache to SQLite
              final mapList = prodsList.map((p) => p.toMap()).toList();
              await AppDatabase.instance.cacheProducts(mapList);
            }
          }
        }
      } catch (e) {
        debugPrint('Fetch home feed failed: $e');
      }

      // 2. Fetch Catalog Products (/v1/customer/products)
      try {
        final prodRes = await ApiService.instance.get('/v1/customer/products');
        if (prodRes.isSuccess && prodRes.data is Map) {
          hasAnySuccess = true;
          final rawList = prodRes.data['data'];
          if (rawList is List) {
            final catalogProds = rawList
                .whereType<Map<String, dynamic>>()
                .map(Product.fromServerJson)
                .toList();
            if (catalogProds.isNotEmpty) {
              // Merge with existing products without duplicates
              final existingIds = _products.map((p) => p.id).toSet();
              for (final p in catalogProds) {
                if (!existingIds.contains(p.id)) {
                  _products.add(p);
                  existingIds.add(p.id);
                }
              }
              await AppDatabase.instance.cacheProducts(_products.map((p) => p.toMap()).toList());
            }
          }
        }
      } catch (e) {
        debugPrint('Fetch products failed: $e');
      }

      // 3. Fetch Brands (/v1/customer/brands)
      try {
        final brandRes = await ApiService.instance.get('/v1/customer/brands');
        if (brandRes.isSuccess && brandRes.data is Map) {
          hasAnySuccess = true;
          final rawList = brandRes.data['data'];
          if (rawList is List) {
            final brandsList = rawList
                .whereType<Map<String, dynamic>>()
                .map(BrandItem.fromServerJson)
                .toList();
            if (brandsList.isNotEmpty) {
              _brands = brandsList;
              await AppDatabase.instance.cacheBrands(brandsList
                  .map((b) => {
                        'id': b.id,
                        'name': b.name,
                        'category': b.tag,
                      })
                  .toList());
            }
          }
        }
      } catch (e) {
        debugPrint('Fetch brands failed: $e');
      }

      // 4. Fetch Businesses (/v1/customer/businesses)
      try {
        final bizRes = await ApiService.instance.get('/v1/customer/businesses');
        if (bizRes.isSuccess && bizRes.data is Map) {
          hasAnySuccess = true;
          final rawList = bizRes.data['data'];
          if (rawList is List) {
            final bizList = rawList
                .whereType<Map<String, dynamic>>()
                .map(BusinessItem.fromServerJson)
                .toList();
            if (bizList.isNotEmpty) {
              _businesses = bizList;
              await _persistBusinessesToCache(_businesses);
            }
          }
        }
      } catch (e) {
        debugPrint('Fetch businesses failed: $e');
      }

      // 5-7: Authenticated user-specific endpoints (only when signed in)
      if (AppController.instance.isLoggedIn) {
        // 5. Fetch User Profile (/v1/auth/me)
        try {
          final userRes = await ApiService.instance.get('/v1/auth/me');
          if (userRes.isSuccess &&
              userRes.data is Map &&
              AppController.instance.isLoggedIn) {
            hasAnySuccess = true;
            final data = userRes.data['data'] is Map
                ? Map<String, dynamic>.from(userRes.data['data'] as Map)
                : Map<String, dynamic>.from(userRes.data as Map);
            final userMap = data['user'] is Map
                ? Map<String, dynamic>.from(data['user'] as Map)
                : <String, dynamic>{};
            final customerMap = data['customer'] is Map
                ? Map<String, dynamic>.from(data['customer'] as Map)
                : <String, dynamic>{};
            if (userMap.isNotEmpty || customerMap.isNotEmpty) {
              final fName = (customerMap['first_name'] ??
                      userMap['first_name'] ??
                      '')
                  .toString()
                  .trim();
              final lName = (customerMap['last_name'] ??
                      userMap['last_name'] ??
                      '')
                  .toString()
                  .trim();
              final uName = (customerMap['username'] ??
                      userMap['username'] ??
                      '')
                  .toString()
                  .trim();
              final email = (customerMap['email'] ?? userMap['email'] ?? '')
                  .toString()
                  .trim();
              final phone = (customerMap['phone'] ?? userMap['phone'] ?? '')
                  .toString()
                  .trim();
              AppController.instance.updateUserProfile(
                AppController.instance.userProfile.copyWith(
                  firstName: fName.isNotEmpty ? fName : null,
                  lastName: lName.isNotEmpty ? lName : null,
                  username: uName.isNotEmpty ? uName : null,
                  email: email.isNotEmpty ? email : null,
                  phone: phone.isNotEmpty ? phone : null,
                ),
              );
            }
          }
        } catch (_) {}

        // 6. Fetch Shipment Addresses (/v1/mobile/customer/shipment-info with fallback)
        try {
          var shipRes = await ApiService.instance.get(
            '/v1/mobile/customer/shipment-info',
          );
          if (!shipRes.isSuccess) {
            shipRes = await ApiService.instance.get('/v1/customer/shipment-info');
          }
          if (shipRes.isSuccess &&
              shipRes.data is Map &&
              AppController.instance.isLoggedIn) {
            hasAnySuccess = true;
            final rawList = shipRes.data['data'];
            if (rawList is List) {
              final addresses = rawList
                  .whereType<Map>()
                  .map(
                    (item) => ShipmentAddress.fromApi(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList();
              AppController.instance.replaceShipmentAddresses(addresses);
            }
          }
        } catch (_) {}

        // 7. Fetch Customer Orders (/v1/customer/orders)
        try {
          final orderRes = await ApiService.instance.get('/v1/customer/orders');
          if (orderRes.isSuccess &&
              orderRes.data is Map &&
              AppController.instance.isLoggedIn) {
            hasAnySuccess = true;
            final rawList = orderRes.data['data'];
            if (rawList is List) {
              final orderMaps = <Map<String, dynamic>>[];
              for (final item in rawList) {
                if (item is Map<String, dynamic>) {
                  final inv = item['invoice'] as Map<String, dynamic>? ?? {};
                  final payMethod = inv['payments'] is List &&
                          (inv['payments'] as List).isNotEmpty
                      ? (inv['payments'][0]['payment_method']?['name']
                              ?.toString() ??
                          'HesabPay')
                      : (inv['notes']?.toString().contains('CHK-') == true
                          ? 'HesabPay'
                          : 'Standard Payment');
                  final double grandTot =
                      double.tryParse(inv['grand_total']?.toString() ?? '0') ??
                          0.0;
                  final double paidAmt =
                      double.tryParse(inv['paid_amount']?.toString() ?? '0') ??
                          0.0;
                  final bool isPaid = (paidAmt >= grandTot && grandTot > 0) ||
                      inv['payment_status_id'] == 2 ||
                      item['status']?.toString().toLowerCase() == 'completed';

                  orderMaps.add({
                    'id': item['id']?.toString(),
                    'order_number':
                        item['order_number']?.toString() ?? 'ORD-${item['id']}',
                    'business_name':
                        inv['issuing_source']?['code']?.toString() ??
                            'Layatanahi Merchant',
                    'branch_name': 'Main Branch',
                    'order_status': item['status']?.toString() ?? 'processing',
                    'payment_status': isPaid ? 'paid' : 'unpaid',
                    'payment_method': payMethod,
                    'invoice_id':
                        inv['id']?.toString() ?? item['invoice_id']?.toString(),
                    'total_price': grandTot.toString(),
                    'order_date': item['created_at']?.toString() ??
                        DateTime.now().toIso8601String(),
                    'items': inv['purchase_products'] ?? [],
                  });
                }
              }
              if (orderMaps.isNotEmpty) {
                _orders = orderMaps;
                await AppDatabase.instance.cacheOrders(orderMaps);
              }
            }
          }
        } catch (_) {}
      }

      _lastSyncTime = DateTime.now();
    } catch (e) {
      if (!hasAnySuccess) {
        _syncError = e.toString();
      }
    } finally {
      _isLoading = false;
      _hasAttemptedSync = true;
      if (hasAnySuccess) {
        _syncError = null;
      } else {
        _syncError ??= 'Could not connect to server. Check your network connection or DNS settings.';
      }
      notifyListeners();
    }

    return hasAnySuccess;
  }

  /// Inserts or updates an order in memory and local SQLite database.
  Future<void> saveOrUpdateOrder(Map<String, dynamic> orderMap) async {
    final existingIdx = _orders.indexWhere((o) =>
        o['id']?.toString() == orderMap['id']?.toString() ||
        o['order_number']?.toString() == orderMap['order_number']?.toString());
    if (existingIdx >= 0) {
      _orders[existingIdx] = {..._orders[existingIdx], ...orderMap};
    } else {
      _orders.insert(0, orderMap);
    }
    await AppDatabase.instance.saveOrUpdateOrder(orderMap);
    notifyListeners();
  }

  /// Updates the payment status of an order across memory and SQLite.
  Future<void> updateOrderPaymentStatus({
    required dynamic orderId,
    required bool isPaid,
    String? statusText,
  }) async {
    final status = statusText ?? (isPaid ? 'paid' : 'unpaid');
    final idStr = orderId.toString();
    for (int i = 0; i < _orders.length; i++) {
      if (_orders[i]['id']?.toString() == idStr ||
          _orders[i]['order_number']?.toString() == idStr ||
          _orders[i]['invoice_id']?.toString() == idStr) {
        _orders[i]['payment_status'] = status;
      }
    }
    await AppDatabase.instance.updateOrderPaymentStatus(idStr, status);
    notifyListeners();
  }

  Future<void> _persistBusinessesToCache(List<BusinessItem> list) async {
    await AppDatabase.instance.cacheBusinesses(
      list
          .map(
            (b) => {
              'id': b.id,
              'name': b.name,
              'category': b.category,
              'rating': 5.0,
              'isVerified': b.isVerified,
              'avatarUrl': b.logoUrl,
              'coverUrl': b.coverUrl,
              'description': b.description,
              'address': b.address,
              'phone': b.phone,
              'whatsapp': b.whatsapp,
              'website': b.website,
              'branches': b.branches.map((br) => br.toMap()).toList(),
            },
          )
          .toList(),
    );
  }

  /// Fetches full business details and branches from `/v1/customer/businesses/{id}`
  /// (with fallback to `/v1/customer/businesses/{id}/branches`), updates the
  /// in-memory and SQLite cache, and returns the hydrated [BusinessItem].
  Future<BusinessItem> fetchBusinessDetail(BusinessItem initial) async {
    BusinessItem current = initial;
    final existingIdx = _businesses.indexWhere(
      (b) =>
          (initial.id.isNotEmpty && b.id == initial.id) ||
          b.name.toLowerCase().trim() == initial.name.toLowerCase().trim(),
    );
    if (existingIdx >= 0 &&
        current.branches.isEmpty &&
        _businesses[existingIdx].branches.isNotEmpty) {
      current = _businesses[existingIdx];
    }

    if (current.id.isEmpty) {
      return current;
    }

    try {
      Map<String, dynamic>? detailMap;
      List<Map<String, dynamic>> rawBranchMaps = const [];

      final detailRes = await ApiService.instance.get(
        '/v1/customer/businesses/${current.id}',
      );
      if (detailRes.isSuccess && detailRes.data is Map) {
        final payload = detailRes.data as Map;
        if (payload['data'] is Map) {
          detailMap = Map<String, dynamic>.from(payload['data'] as Map);
        } else {
          detailMap = Map<String, dynamic>.from(payload);
        }
        rawBranchMaps = BusinessItem.extractBranchMaps(detailMap);
        if (rawBranchMaps.isEmpty) {
          rawBranchMaps = BusinessItem.extractBranchMaps(payload);
        }
      }

      // If the detail endpoint didn't include branches, check `/v1/customer/businesses/{id}/branches`
      if (rawBranchMaps.isEmpty) {
        final branchesRes = await ApiService.instance.get(
          '/v1/customer/businesses/${current.id}/branches',
        );
        if (branchesRes.isSuccess && branchesRes.data != null) {
          rawBranchMaps = BusinessItem.extractBranchMaps(branchesRes.data);
        }
      }

      bool didUpdateFromServer = false;
      if (detailMap != null) {
        didUpdateFromServer = true;
        if (rawBranchMaps.isNotEmpty) {
          detailMap['branches'] = rawBranchMaps;
        }
        final parsed = BusinessItem.fromServerJson(detailMap);
        // Preserve existing non-fallback branches if the server returned none
        final hasExistingRealBranches = current.branches.any(
          (br) => !br.id.startsWith('fallback_'),
        );
        final parsedHasRealBranches = parsed.branches.any(
          (br) => !br.id.startsWith('fallback_'),
        );
        current = parsed.copyWith(
          icon: current.icon,
          branches: (!parsedHasRealBranches && hasExistingRealBranches)
              ? current.branches
              : parsed.branches,
        );
      } else if (rawBranchMaps.isNotEmpty) {
        didUpdateFromServer = true;
        final parsedBranches = rawBranchMaps
            .map(
              (br) => BusinessBranch.fromMap(
                br,
                fallbackBusinessName: current.name,
                fallbackAddress: current.address,
                fallbackPhone: current.phone,
                fallbackWhatsapp: current.whatsapp,
                fallbackCity: current.city,
              ),
            )
            .toList();
        current = current.copyWith(branches: parsedBranches);
      }

      if (didUpdateFromServer && existingIdx >= 0) {
        final updatedList = List<BusinessItem>.from(_businesses);
        updatedList[existingIdx] = current;
        _businesses = updatedList;
        try {
          await _persistBusinessesToCache(_businesses);
        } catch (_) {}
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Fetch business detail failed: $e');
    }

    return current;
  }
}
