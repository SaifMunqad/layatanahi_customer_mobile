part of '../app_data_manager.dart';

/// Cache loading, background backend synchronization, shipment sync, and
/// business hydration operations for [AppDataManager].
mixin _AppDataSyncMixin on _AppDataManagerBase {
  /// Loads SQLite cache immediately then initiates backend sync.
  Future<void> initAndSync() async {
    await loadFromLocalCache();
    await syncFromBackend();
  }

  /// Loads cached records from SQLite for the active `(userId, languageCode)`
  /// partition.
  Future<void> loadFromLocalCache({bool onlyIfEmpty = false}) async {
    try {
      if (!onlyIfEmpty ||
          (!productsState.hasAttemptedSync && productsState.items.isEmpty)) {
        final cachedProds = await AppDatabase.instance.getCachedProducts();
        if (cachedProds.isNotEmpty &&
            (!onlyIfEmpty ||
                (!productsState.hasAttemptedSync &&
                    productsState.items.isEmpty))) {
          productsState._setCachedItems(
            cachedProds
                .map(Product.fromDbMap)
                .where((p) => !p.id.startsWith('p'))
                .toList(),
          );
        }
      }

      if (!onlyIfEmpty ||
          (!categoriesState.hasAttemptedSync &&
              categoriesState.items.isEmpty)) {
        final cachedCats = await AppDatabase.instance.getCachedCategories();
        if (cachedCats.isNotEmpty &&
            (!onlyIfEmpty ||
                (!categoriesState.hasAttemptedSync &&
                    categoriesState.items.isEmpty))) {
          categoriesState._setCachedItems(
            cachedCats.map(CategoryItem.fromDbMap).toList(),
          );
        }
      }

      if (!onlyIfEmpty ||
          (!brandsState.hasAttemptedSync && brandsState.items.isEmpty)) {
        final cachedBrands = await AppDatabase.instance.getCachedBrands();
        if (cachedBrands.isNotEmpty &&
            (!onlyIfEmpty ||
                (!brandsState.hasAttemptedSync &&
                    brandsState.items.isEmpty))) {
          brandsState._setCachedItems(cachedBrands.map(brandFromDbRow).toList());
        }
      }

      if (!onlyIfEmpty ||
          (!businessesState.hasAttemptedSync &&
              businessesState.items.isEmpty)) {
        final cachedBusinesses =
            await AppDatabase.instance.getCachedBusinesses();
        if (cachedBusinesses.isNotEmpty &&
            (!onlyIfEmpty ||
                (!businessesState.hasAttemptedSync &&
                    businessesState.items.isEmpty))) {
          businessesState._setCachedItems(
            cachedBusinesses.map(businessFromDbRow).toList(),
          );
        }
      }

      if (!onlyIfEmpty || _orders.isEmpty) {
        final cachedOrders = await AppDatabase.instance.getCachedOrders();
        if (cachedOrders.isNotEmpty && (!onlyIfEmpty || _orders.isEmpty)) {
          _orders = cachedOrders;
          _ordersTotal = cachedOrders.length;
        }
      }

      if (!onlyIfEmpty || _payments.isEmpty) {
        final cachedPayments = await AppDatabase.instance.getCachedPayments();
        if (cachedPayments.isNotEmpty && (!onlyIfEmpty || _payments.isEmpty)) {
          _payments = cachedPayments;
          _paymentsTotal = cachedPayments.length;
        }
      }

      await pruneExpiredAndOrphanedPayments(notify: false);
      _normalizeProductsBusinessNames();
      notifyListeners();
    } catch (_) {}
  }

  /// Synchronizes tabs and authenticated user data from the backend, coalescing
  /// concurrent invocations onto a single in-flight future.
  Future<bool> syncFromBackend() {
    if (_activeSyncFuture != null) {
      return _activeSyncFuture!;
    }
    final future = _performFullSync().whenComplete(() {
      _activeSyncFuture = null;
    });
    _activeSyncFuture = future;
    return future;
  }

  Future<bool> _performFullSync() async {
    _isSyncingAll = true;
    _syncError = null;
    notifyListeners();

    var hasAnySuccess = false;
    try {
      final productsOk = await refreshProducts();
      if (productsOk) {
        hasAnySuccess = true;
        _syncError = null;
        _lastSyncTime = DateTime.now();
      }
      _isSyncingAll = false;
      _hasAttemptedSync = true;
      notifyListeners();

      if (productsOk) {
        if (!categoriesState.hasAttemptedSync && !categoriesState.isLoading) {
          if (await refreshCategories()) {
            hasAnySuccess = true;
          }
        }
        if (!businessesState.hasAttemptedSync && !businessesState.isLoading) {
          if (await refreshBusinesses()) {
            hasAnySuccess = true;
          }
        }
        if (!brandsState.hasAttemptedSync && !brandsState.isLoading) {
          if (await refreshBrands()) {
            hasAnySuccess = true;
          }
        }

        if (AppController.instance.isLoggedIn) {
          if (await _syncUserProfile()) {
            hasAnySuccess = true;
          }
          if (await syncShipmentInfo()) {
            hasAnySuccess = true;
          }
          final orders = await fetchUserOrders();
          if (orders.isNotEmpty) {
            hasAnySuccess = true;
          }
          await fetchUserPayments();
        }
      }
      _lastSyncTime = DateTime.now();
    } catch (e) {
      if (!hasAnySuccess) {
        _syncError = e.toString();
      }
    } finally {
      _isSyncingAll = false;
      _hasAttemptedSync = true;
      if (hasAnySuccess) {
        _syncError = null;
      } else {
        _syncError ??=
            'Could not connect to server. Check your network connection or DNS settings.';
      }
      notifyListeners();
    }
    return hasAnySuccess;
  }

  Future<bool> _syncUserProfile() async {
    if (!AppController.instance.isLoggedIn) {
      return false;
    }
    try {
      final userRes = await ApiService.instance.get('/v1/auth/me');
      if (userRes.isSuccess &&
          userRes.data is Map &&
          AppController.instance.isLoggedIn) {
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
          final fName =
              (customerMap['first_name'] ?? userMap['first_name'] ?? '')
                  .toString()
                  .trim();
          final lName =
              (customerMap['last_name'] ?? userMap['last_name'] ?? '')
                  .toString()
                  .trim();
          final uName = (customerMap['username'] ?? userMap['username'] ?? '')
              .toString()
              .trim();
          final email =
              (customerMap['email'] ?? userMap['email'] ?? '').toString().trim();
          final phone =
              (customerMap['phone'] ?? userMap['phone'] ?? '').toString().trim();

          final current = AppController.instance.userProfile;
          final nextFirst = fName.isNotEmpty ? fName : current.firstName;
          final nextLast = lName.isNotEmpty ? lName : current.lastName;
          final nextUser = uName.isNotEmpty ? uName : current.username;
          final nextEmail = email.isNotEmpty ? email : current.email;
          final nextPhone = phone.isNotEmpty ? phone : current.phone;

          if (nextFirst != current.firstName ||
              nextLast != current.lastName ||
              nextUser != current.username ||
              nextEmail != current.email ||
              nextPhone != current.phone) {
            AppController.instance.updateUserProfile(
              current.copyWith(
                firstName: nextFirst,
                lastName: nextLast,
                username: nextUser,
                email: nextEmail,
                phone: nextPhone,
              ),
            );
          }
        }
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Synchronizes orders, payments, and shipment addresses for the signed-in
  /// user.
  Future<void> syncUserData() async {
    if (!AppController.instance.isLoggedIn) {
      return;
    }
    try {
      await Future.wait([
        fetchUserOrders(forceRefresh: true),
        fetchUserPayments(forceRefresh: true),
        syncShipmentInfo(),
      ]);
    } catch (e, stack) {
      AppLogService.instance.logError(
        'syncUserData failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
  }

  /// Synchronizes customer shipment addresses from `/v1/customer/shipment-info`.
  Future<bool> syncShipmentInfo() async {
    if (!AppController.instance.isLoggedIn) {
      return false;
    }
    try {
      final shipRes = await ApiService.instance.get(
        '/v1/customer/shipment-info',
      );
      if (shipRes.isSuccess &&
          shipRes.data != null &&
          AppController.instance.isLoggedIn) {
        List? rawList;
        if (shipRes.data is List) {
          rawList = shipRes.data as List;
        } else if (shipRes.data is Map) {
          final d = shipRes.data['data'];
          if (d is List) {
            rawList = d;
          } else if (d is Map && d['data'] is List) {
            rawList = d['data'] as List;
          } else if (shipRes.data['shipment_info'] is List) {
            rawList = shipRes.data['shipment_info'] as List;
          } else if (shipRes.data['addresses'] is List) {
            rawList = shipRes.data['addresses'] as List;
          }
        }

        if (rawList != null) {
          final addresses = rawList
              .whereType<Map>()
              .map(
                (item) => ShipmentAddress.fromApi(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();
          AppController.instance.replaceShipmentAddresses(addresses);
          return true;
        }
      }
    } catch (e, stack) {
      AppLogService.instance.logError(
        'syncShipmentInfo failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
    return false;
  }
}
