part of '../app_data_manager.dart';

/// Per-tab paginated fetch, ETag revalidation, deduplication, and 7-day
/// [AppCacheStore] persistence for [AppDataManager].
mixin _AppDataTabsMixin on _AppDataManagerBase {
  /// Refreshes page 1 of Home products and caches them on success.
  @override
  Future<bool> refreshProducts() => _refreshTab<Product>(
    cacheKey: AppCacheStore.keyProducts,
    state: productsState,
    fetcher: fetchProductsPage,
    onSuccessCache: (items, etag) async {
      _normalizeProductsBusinessNames();
      AppController.instance.reconcileCartWithProducts(items);
      if (AppCacheStore.instance.isInitialized) {
        await AppCacheStore.instance.write(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyProducts,
          locale: _activeLocale,
          data: items.map((p) => p.toMap()).toList(),
          etag: etag,
        );
      }
    },
  );

  /// Loads the next page of Home products and appends unique items in memory
  /// without overwriting page-1 disk cache.
  Future<bool> loadMoreProducts() => _loadMoreTab<Product>(
    state: productsState,
    fetcher: (page) => fetchProductsPage(page),
    onAfterAppend: (items) {
      _normalizeProductsBusinessNames();
      AppController.instance.reconcileCartWithProducts(items);
    },
  );

  /// Refreshes page 1 of Home categories and warms category icon cache.
  @override
  Future<bool> refreshCategories() => _refreshTab<CategoryItem>(
    cacheKey: AppCacheStore.keyCategories,
    state: categoriesState,
    fetcher: (page, {ifNoneMatch}) => fetchCategoriesPage(
      page,
      ifNoneMatch: ifNoneMatch,
      onHomeBanners: _handleHomeBanners,
    ),
    onSuccessCache: _cacheCategoriesAndImages,
  );

  /// Loads the next page of Home categories and warms category icon cache.
  Future<bool> loadMoreCategories() => _loadMoreTab<CategoryItem>(
    state: categoriesState,
    fetcher: (page) => fetchCategoriesPage(
      page,
      onHomeBanners: _handleHomeBanners,
    ),
    onAfterAppend: (items) {
      for (final c in items) {
        if (c.imageUrl != null && c.imageUrl!.isNotEmpty) {
          unawaited(
            AppImageCacheService.instance.getOrFetchImageFile(c.imageUrl!),
          );
        }
      }
    },
  );

  void _handleHomeBanners(List<Map<String, dynamic>> banners) {
    _banners = banners;
    if (AppCacheStore.instance.isInitialized) {
      unawaited(
        AppCacheStore.instance.write(
          scope: CacheScope.catalog,
          key: AppCacheStore.keyBanners,
          locale: _activeLocale,
          data: banners,
        ),
      );
    }
  }

  Future<void> _cacheCategoriesAndImages(
    List<CategoryItem> items,
    String? etag,
  ) async {
    if (AppCacheStore.instance.isInitialized) {
      await AppCacheStore.instance.write(
        scope: CacheScope.catalog,
        key: AppCacheStore.keyCategories,
        locale: _activeLocale,
        data: items.map((c) => c.toJson()).toList(),
        etag: etag,
      );
    }
    for (final c in items) {
      if (c.imageUrl != null && c.imageUrl!.isNotEmpty) {
        unawaited(
          AppImageCacheService.instance.getOrFetchImageFile(c.imageUrl!),
        );
      }
    }
  }

  /// Refreshes page 1 of verified businesses and caches them on success.
  @override
  Future<bool> refreshBusinesses() => _refreshTab<BusinessItem>(
    cacheKey: AppCacheStore.keyBusinesses,
    state: businessesState,
    fetcher: fetchBusinessesPage,
    onSuccessCache: (items, etag) async {
      _normalizeProductsBusinessNames();
      await _persistBusinessesToCache(items, etag: etag);
    },
  );

  /// Loads the next page of verified businesses and appends unique entries.
  Future<bool> loadMoreBusinesses() => _loadMoreTab<BusinessItem>(
    state: businessesState,
    fetcher: (page) => fetchBusinessesPage(page),
    onAfterAppend: (_) => _normalizeProductsBusinessNames(),
  );

  /// Refreshes page 1 of official brands and caches them on success.
  @override
  Future<bool> refreshBrands() => _refreshTab<BrandItem>(
    cacheKey: AppCacheStore.keyBrands,
    state: brandsState,
    fetcher: fetchBrandsPage,
    onSuccessCache: _cacheBrandsList,
  );

  /// Loads the next page of official brands and appends unique entries.
  Future<bool> loadMoreBrands() => _loadMoreTab<BrandItem>(
    state: brandsState,
    fetcher: (page) => fetchBrandsPage(page),
  );

  Future<void> _cacheBrandsList(List<BrandItem> items, String? etag) async {
    if (!AppCacheStore.instance.isInitialized) {
      return;
    }
    await AppCacheStore.instance.write(
      scope: CacheScope.catalog,
      key: AppCacheStore.keyBrands,
      locale: _activeLocale,
      data: items.map(brandToCacheJson).toList(),
      etag: etag,
    );
  }

  Future<bool> _refreshTab<T>({
    required String cacheKey,
    required PaginatedTabState<T> state,
    required Future<ParsedPage<T>?> Function(int page, {String? ifNoneMatch})
        fetcher,
    Future<void> Function(List<T> items, String? etag)? onSuccessCache,
  }) {
    if (state._inFlightRefresh != null) {
      return state._inFlightRefresh!;
    }

    final generation = ++state._generation;
    state._inFlightLoadMore = null;
    state._isLoading = true;
    state._isLoadingMore = false;
    state._error = null;
    state._notify();
    notifyListeners();

    final requestEtag = state._items.isNotEmpty ? _etags[cacheKey] : null;

    final future = () async {
      var success = false;
      try {
        final parsed = await fetcher(1, ifNoneMatch: requestEtag);
        if (generation != state._generation) {
          return false;
        }

        if (parsed != null) {
          success = true;
          state._error = null;
          state._lastSyncTime = DateTime.now();
          _lastSyncTime = state._lastSyncTime;
          _syncError = null;

          if (parsed.isNotModified) {
            state._currentPage = math.max(1, state._currentPage);
            _recordValidation(
              cacheKey,
              etag: parsed.etag ?? requestEtag,
              freshness: CacheFreshness.fresh,
            );
            if (AppCacheStore.instance.isInitialized) {
              try {
                await AppCacheStore.instance.touchValidation(
                  scope: CacheScope.catalog,
                  key: cacheKey,
                  locale: _activeLocale,
                  etag: parsed.etag,
                );
              } catch (_) {}
            }
          } else {
            if (parsed.etag != null && parsed.etag!.trim().isNotEmpty) {
              _etags[cacheKey] = parsed.etag!.trim();
            } else {
              _etags.remove(cacheKey);
            }
            _recordValidation(
              cacheKey,
              etag: parsed.etag,
              freshness: CacheFreshness.fresh,
            );

            final deduped = _dedupeList(parsed.items, state.idSelector);
            final isUnchanged =
                state._items.isNotEmpty &&
                _areItemsEquivalent(state._items, deduped, state);

            state._currentPage = parsed.currentPage;
            state._lastPage = math.max(parsed.currentPage, parsed.lastPage);
            state._perPage = parsed.perPage;
            state._total = parsed.total;

            if (isUnchanged) {
              if (AppCacheStore.instance.isInitialized) {
                try {
                  await AppCacheStore.instance.touchValidation(
                    scope: CacheScope.catalog,
                    key: cacheKey,
                    locale: _activeLocale,
                    etag: parsed.etag,
                  );
                } catch (_) {}
              }
            } else {
              state._items = deduped;
              if (onSuccessCache != null) {
                try {
                  await onSuccessCache(state._items, parsed.etag);
                } catch (_) {}
              }
            }
          }
        } else {
          const msg =
              'Could not connect to server. Please check your internet connection and try again.';
          state._error = msg;
          if (identical(state, productsState) || !_hasAttemptedSync) {
            _syncError = msg;
          }
        }
      } catch (e) {
        if (generation != state._generation) {
          return false;
        }
        final msg = sanitizeUserErrorMessage(e.toString());
        state._error = msg;
        if (identical(state, productsState) || !_hasAttemptedSync) {
          _syncError = msg;
        }
      } finally {
        if (generation == state._generation) {
          state._isLoading = false;
          state._hasAttemptedSync = true;
          state._inFlightRefresh = null;
          state._notify();
          notifyListeners();
        }
      }
      return success;
    }();

    state._inFlightRefresh = future;
    return future;
  }

  Future<bool> _loadMoreTab<T>({
    required PaginatedTabState<T> state,
    required Future<ParsedPage<T>?> Function(int page) fetcher,
    void Function(List<T> items)? onAfterAppend,
  }) {
    if (!state.hasMore || state._isLoading) {
      return Future.value(false);
    }
    if (state._inFlightLoadMore != null) {
      return state._inFlightLoadMore!;
    }

    final nextPage = state._currentPage + 1;
    if (nextPage > state._lastPage) {
      return Future.value(false);
    }

    final generation = state._generation;
    state._isLoadingMore = true;
    state._notify();

    final future = () async {
      var success = false;
      try {
        final parsed = await fetcher(nextPage);
        if (generation != state._generation) {
          return false;
        }

        if (parsed != null) {
          success = true;
          if (parsed.items.isEmpty) {
            state._currentPage = state._lastPage;
          } else {
            final existingIds = <String>{};
            for (final item in state._items) {
              final id = state.idSelector(item).trim();
              if (id.isNotEmpty) {
                existingIds.add(id);
              }
            }
            for (final item in parsed.items) {
              final id = state.idSelector(item).trim();
              if (id.isEmpty || existingIds.add(id)) {
                state._items.add(item);
              }
            }
            state._currentPage = parsed.currentPage;
            state._lastPage = math.max(parsed.currentPage, parsed.lastPage);
            state._perPage = parsed.perPage;
            state._total = parsed.total;
            state._lastSyncTime = DateTime.now();
            _lastSyncTime = state._lastSyncTime;
            onAfterAppend?.call(state._items);
          }
        }
      } catch (e) {
        debugPrint('Load more page $nextPage failed: $e');
      } finally {
        if (generation == state._generation) {
          state._isLoadingMore = false;
          state._inFlightLoadMore = null;
          state._notify();
          notifyListeners();
        }
      }
      return success;
    }();

    state._inFlightLoadMore = future;
    return future;
  }

  List<T> _dedupeList<T>(List<T> items, String Function(T) idSelector) {
    final seen = <String>{};
    final result = <T>[];
    for (final item in items) {
      final id = idSelector(item).trim();
      if (id.isEmpty || seen.add(id)) {
        result.add(item);
      }
    }
    return result;
  }

  bool _areItemsEquivalent<T>(
    List<T> existing,
    List<T> incoming,
    PaginatedTabState<T> state,
  ) {
    if (existing.length != incoming.length) {
      return false;
    }
    final sig = state.signatureSelector ?? state.idSelector;
    for (var i = 0; i < existing.length; i++) {
      if (sig(existing[i]) != sig(incoming[i])) {
        return false;
      }
    }
    return true;
  }
}
