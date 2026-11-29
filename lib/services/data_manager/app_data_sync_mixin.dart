part of '../app_data_manager.dart';

/// Cache loading, background backend synchronization, SWR revalidation,
/// shipment sync, and business hydration operations for [AppDataManager].
mixin _AppDataSyncMixin on _AppDataManagerBase {
  /// Loads cached catalog and user data immediately then initiates backend sync.
  Future<void> initAndSync() async {
    await loadFromLocalCache();
    await syncFromBackend();
  }

  /// Loads cached records from [AppCacheStore] (valid up to 7 days offline)
  /// for the active `(userId, languageCode)` partition.
  Future<void> loadFromLocalCache({bool onlyIfEmpty = false}) async {
    try {
      if (!AppCacheStore.instance.isInitialized) {
        await AppCacheStore.instance.init();
      }
      final locale = _activeLocale;
      final userId = _activeUserId;

      if (!onlyIfEmpty ||
          (!productsState.hasAttemptedSync && productsState.items.isEmpty)) {
        final res = await AppCacheStore.instance.read(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyProducts,
          locale: locale,
          policy: CachePolicy.catalog,
        );
        if (res != null && res.envelope.data is List) {
          _recordValidation(
            AppCacheStore.keyProducts,
            etag: res.envelope.etag,
            freshness: res.freshness,
            validatedAt: res.envelope.lastValidatedAt,
          );
          final cachedProds = (res.envelope.data as List)
              .whereType<Map>()
              .map((m) => Product.fromCacheJson(Map<String, dynamic>.from(m)))
              .where((p) => !p.id.startsWith('p'))
              .toList();
          if (cachedProds.isNotEmpty &&
              (!onlyIfEmpty ||
                  (!productsState.hasAttemptedSync &&
                      productsState.items.isEmpty))) {
            productsState._setCachedItems(cachedProds);
            AppController.instance.reconcileCartWithProducts(cachedProds);
          }
        }
      }

      if (!onlyIfEmpty ||
          (!categoriesState.hasAttemptedSync &&
              categoriesState.items.isEmpty)) {
        final res = await AppCacheStore.instance.read(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyCategories,
          locale: locale,
          policy: CachePolicy.catalog,
        );
        if (res != null && res.envelope.data is List) {
          _recordValidation(
            AppCacheStore.keyCategories,
            etag: res.envelope.etag,
            freshness: res.freshness,
            validatedAt: res.envelope.lastValidatedAt,
          );
          final cachedCats = (res.envelope.data as List)
              .whereType<Map>()
              .map((m) => CategoryItem.fromJson(Map<String, dynamic>.from(m)))
              .toList();
          if (cachedCats.isNotEmpty &&
              (!onlyIfEmpty ||
                  (!categoriesState.hasAttemptedSync &&
                      categoriesState.items.isEmpty))) {
            categoriesState._setCachedItems(cachedCats);
          }
        }
      }

      if (!onlyIfEmpty || _banners.isEmpty) {
        final res = await AppCacheStore.instance.read(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyBanners,
          locale: locale,
          policy: CachePolicy.catalog,
        );
        if (res != null && res.envelope.data is List) {
          _recordValidation(
            AppCacheStore.keyBanners,
            etag: res.envelope.etag,
            freshness: res.freshness,
            validatedAt: res.envelope.lastValidatedAt,
          );
          final cachedBanners = (res.envelope.data as List)
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
          if (cachedBanners.isNotEmpty && (!onlyIfEmpty || _banners.isEmpty)) {
            _banners = cachedBanners;
          }
        }
      }

      if (!onlyIfEmpty ||
          (!brandsState.hasAttemptedSync && brandsState.items.isEmpty)) {
        final res = await AppCacheStore.instance.read(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyBrands,
          locale: locale,
          policy: CachePolicy.catalog,
        );
        if (res != null && res.envelope.data is List) {
          _recordValidation(
            AppCacheStore.keyBrands,
            etag: res.envelope.etag,
            freshness: res.freshness,
            validatedAt: res.envelope.lastValidatedAt,
          );
          final cachedBrands = (res.envelope.data as List)
              .whereType<Map>()
              .map(
                (m) => brandFromCacheJson(Map<String, dynamic>.from(m)),
              )
              .toList();
          if (cachedBrands.isNotEmpty &&
              (!onlyIfEmpty ||
                  (!brandsState.hasAttemptedSync &&
                      brandsState.items.isEmpty))) {
            brandsState._setCachedItems(cachedBrands);
          }
        }
      }

      if (!onlyIfEmpty ||
          (!businessesState.hasAttemptedSync &&
              businessesState.items.isEmpty)) {
        final res = await AppCacheStore.instance.read(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyBusinesses,
          locale: locale,
          policy: CachePolicy.catalog,
        );
        if (res != null && res.envelope.data is List) {
          _recordValidation(
            AppCacheStore.keyBusinesses,
            etag: res.envelope.etag,
            freshness: res.freshness,
            validatedAt: res.envelope.lastValidatedAt,
          );
          final cachedBusinesses = (res.envelope.data as List)
              .whereType<Map>()
              .map(
                (m) => businessFromCacheJson(Map<String, dynamic>.from(m)),
              )
              .toList();
          if (cachedBusinesses.isNotEmpty &&
              (!onlyIfEmpty ||
                  (!businessesState.hasAttemptedSync &&
                      businessesState.items.isEmpty))) {
            businessesState._setCachedItems(cachedBusinesses);
          }
        }
      }

      if (AppController.instance.isLoggedIn) {
        if (!onlyIfEmpty || _orders.isEmpty) {
          final res = await AppCacheStore.instance.read(
            scope: CacheScope.user,
            key: AppCacheStore.keyOrders,
            locale: locale,
            userId: userId,
            policy: CachePolicy.userData,
          );
          if (res != null && res.envelope.data is List) {
            _recordValidation(
              AppCacheStore.keyOrders,
              etag: res.envelope.etag,
              freshness: res.freshness,
              validatedAt: res.envelope.lastValidatedAt,
            );
            final cachedOrders = (res.envelope.data as List)
                .whereType<Map>()
                .map((m) => Map<String, dynamic>.from(m))
                .toList();
            if (cachedOrders.isNotEmpty && (!onlyIfEmpty || _orders.isEmpty)) {
              _orders = cachedOrders;
              _ordersTotal = cachedOrders.length;
            }
          }
        }

        if (!onlyIfEmpty || _payments.isEmpty) {
          final res = await AppCacheStore.instance.read(
            scope: CacheScope.user,
            key: AppCacheStore.keyPayments,
            locale: locale,
            userId: userId,
            policy: CachePolicy.userData,
          );
          if (res != null && res.envelope.data is List) {
            _recordValidation(
              AppCacheStore.keyPayments,
              etag: res.envelope.etag,
              freshness: res.freshness,
              validatedAt: res.envelope.lastValidatedAt,
            );
            final cachedPayments = (res.envelope.data as List)
                .whereType<Map>()
                .map((m) => Map<String, dynamic>.from(m))
                .toList();
            if (cachedPayments.isNotEmpty &&
                (!onlyIfEmpty || _payments.isEmpty)) {
              _payments = cachedPayments;
              _paymentsTotal = cachedPayments.length;
            }
          }
        }
      }

      await pruneExpiredAndOrphanedPayments(notify: false);
      _normalizeProductsBusinessNames();
      notifyListeners();
    } catch (_) {}
  }

  /// Synchronizes tabs and authenticated user data from the backend, coalescing
  /// concurrent invocations onto a single in-flight future.
  @override
  Future<bool> syncFromBackend({bool force = false}) {
    if (_activeSyncFuture != null) {
      return _activeSyncFuture!;
    }
    final future = _performFullSync(force: force).whenComplete(() {
      _activeSyncFuture = null;
    });
    _activeSyncFuture = future;
    return future;
  }

  Future<bool> _performFullSync({bool force = false}) async {
    _isSyncingAll = true;
    _syncError = null;
    notifyListeners();

    var hasAnySuccess = false;
    try {
      final needProducts =
          force ||
          productsState._items.isEmpty ||
          !_isCacheFresh(AppCacheStore.keyProducts, CachePolicy.catalog);
      final productsOk = needProducts ? await refreshProducts() : true;
      if (!needProducts) {
        productsState._hasAttemptedSync = true;
        productsState._currentPage = math.max(1, productsState._currentPage);
      }
      if (productsOk) {
        hasAnySuccess = true;
        _syncError = null;
        _lastSyncTime = DateTime.now();
      }
      _isSyncingAll = false;
      _hasAttemptedSync = true;
      notifyListeners();

      if (productsOk) {
        if ((force ||
                (!categoriesState.hasAttemptedSync &&
                    !_isCacheFresh(
                      AppCacheStore.keyCategories,
                      CachePolicy.catalog,
                    ))) &&
            !categoriesState.isLoading) {
          if (await refreshCategories()) {
            hasAnySuccess = true;
          }
        } else if (categoriesState._items.isNotEmpty &&
            _isCacheFresh(AppCacheStore.keyCategories, CachePolicy.catalog)) {
          categoriesState._hasAttemptedSync = true;
          categoriesState._currentPage = math.max(
            1,
            categoriesState._currentPage,
          );
        }

        if ((force ||
                (!businessesState.hasAttemptedSync &&
                    !_isCacheFresh(
                      AppCacheStore.keyBusinesses,
                      CachePolicy.catalog,
                    ))) &&
            !businessesState.isLoading) {
          if (await refreshBusinesses()) {
            hasAnySuccess = true;
          }
        } else if (businessesState._items.isNotEmpty &&
            _isCacheFresh(AppCacheStore.keyBusinesses, CachePolicy.catalog)) {
          businessesState._hasAttemptedSync = true;
          businessesState._currentPage = math.max(
            1,
            businessesState._currentPage,
          );
        }

        if ((force ||
                (!brandsState.hasAttemptedSync &&
                    !_isCacheFresh(
                      AppCacheStore.keyBrands,
                      CachePolicy.catalog,
                    ))) &&
            !brandsState.isLoading) {
          if (await refreshBrands()) {
            hasAnySuccess = true;
          }
        } else if (brandsState._items.isNotEmpty &&
            _isCacheFresh(AppCacheStore.keyBrands, CachePolicy.catalog)) {
          brandsState._hasAttemptedSync = true;
          brandsState._currentPage = math.max(1, brandsState._currentPage);
        }

        if (AppController.instance.isLoggedIn) {
          if (await _syncUserProfile()) {
            hasAnySuccess = true;
          }
          if (force ||
              AppController.instance.shipmentAddresses.isEmpty ||
              !_isCacheFresh(AppCacheStore.keyAddresses, CachePolicy.userData)) {
            if (await syncShipmentInfo()) {
              hasAnySuccess = true;
            }
          }
          if (force ||
              _orders.isEmpty ||
              !_isCacheFresh(AppCacheStore.keyOrders, CachePolicy.userData)) {
            final orders = await fetchUserOrders(forceRefresh: force);
            if (orders.isNotEmpty) {
              hasAnySuccess = true;
            }
          }
          if (force ||
              _payments.isEmpty ||
              !_isCacheFresh(AppCacheStore.keyPayments, CachePolicy.userData)) {
            await fetchUserPayments(forceRefresh: force);
          }
        }
      }
      _lastSyncTime = DateTime.now();
    } catch (e) {
      if (!hasAnySuccess) {
        _syncError = sanitizeUserErrorMessage(e.toString());
      }
    } finally {
      _isSyncingAll = false;
      _hasAttemptedSync = true;
      if (hasAnySuccess) {
        _syncError = null;
      } else {
        _syncError ??=
            'Could not connect to server. Please check your internet connection and try again.';
      }
      notifyListeners();
    }
    return hasAnySuccess;
  }

  /// Revalidates only stale catalog/user feeds in the background (typically on
  /// app foreground resume).
  Future<void> revalidateIfStale() async {
    if (_isSyncingAll || _activeSyncFuture != null) {
      return;
    }

    if (!productsState.isLoading &&
        (productsState._items.isEmpty ||
            !_isCacheFresh(AppCacheStore.keyProducts, CachePolicy.catalog))) {
      unawaited(refreshProducts());
    }

    if (!categoriesState.isLoading &&
        (categoriesState._items.isNotEmpty || categoriesState.hasAttemptedSync) &&
        !_isCacheFresh(AppCacheStore.keyCategories, CachePolicy.catalog)) {
      unawaited(refreshCategories());
    }

    if (!businessesState.isLoading &&
        (businessesState._items.isNotEmpty || businessesState.hasAttemptedSync) &&
        !_isCacheFresh(AppCacheStore.keyBusinesses, CachePolicy.catalog)) {
      unawaited(refreshBusinesses());
    }

    if (!brandsState.isLoading &&
        (brandsState._items.isNotEmpty || brandsState.hasAttemptedSync) &&
        !_isCacheFresh(AppCacheStore.keyBrands, CachePolicy.catalog)) {
      unawaited(refreshBrands());
    }

    if (AppController.instance.isLoggedIn) {
      if (!_isCacheFresh(AppCacheStore.keyOrders, CachePolicy.userData)) {
        unawaited(fetchUserOrders());
      }
      if (!_isCacheFresh(AppCacheStore.keyPayments, CachePolicy.userData)) {
        unawaited(fetchUserPayments());
      }
      if (!_isCacheFresh(AppCacheStore.keyAddresses, CachePolicy.userData)) {
        unawaited(syncShipmentInfo());
      }
    }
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
  @override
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
          _recordValidation(AppCacheStore.keyAddresses, etag: shipRes.etag);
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
