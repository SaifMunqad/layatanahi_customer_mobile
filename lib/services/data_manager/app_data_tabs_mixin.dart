part of '../app_data_manager.dart';

/// Per-tab paginated fetch, refresh, deduplication, and SQLite persistence for
/// [AppDataManager].
mixin _AppDataTabsMixin on _AppDataManagerBase {
  /// Refreshes page 1 of Home products and caches them on success.
  @override
  Future<bool> refreshProducts() => _refreshTab<Product>(
    state: productsState,
    fetcher: fetchProductsPage,
    onSuccessCache: (items) async {
      _normalizeProductsBusinessNames();
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.cacheProducts(
          items.map((p) => p.toMap()).toList(),
        );
      }
    },
  );

  /// Loads the next page of Home products and appends unique items.
  Future<bool> loadMoreProducts() => _loadMoreTab<Product>(
    state: productsState,
    fetcher: fetchProductsPage,
    onSuccessCache: (items) async {
      _normalizeProductsBusinessNames();
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.cacheProducts(
          items.map((p) => p.toMap()).toList(),
        );
      }
    },
  );

  /// Refreshes page 1 of Home categories and warms category icon cache.
  @override
  Future<bool> refreshCategories() => _refreshTab<CategoryItem>(
    state: categoriesState,
    fetcher: (page) => fetchCategoriesPage(
      page,
      onHomeBanners: (banners) => _banners = banners,
    ),
    onSuccessCache: _cacheCategoriesAndImages,
  );

  /// Loads the next page of Home categories and warms category icon cache.
  Future<bool> loadMoreCategories() => _loadMoreTab<CategoryItem>(
    state: categoriesState,
    fetcher: (page) => fetchCategoriesPage(
      page,
      onHomeBanners: (banners) => _banners = banners,
    ),
    onSuccessCache: _cacheCategoriesAndImages,
  );

  Future<void> _cacheCategoriesAndImages(List<CategoryItem> items) async {
    if (!AppDatabase.instance.isOpen) {
      return;
    }
    await AppDatabase.instance.cacheCategories(
      items.map((c) => c.toDbMap()).toList(),
    );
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
    state: businessesState,
    fetcher: fetchBusinessesPage,
    onSuccessCache: (items) async {
      _normalizeProductsBusinessNames();
      if (AppDatabase.instance.isOpen) {
        await _persistBusinessesToCache(items);
      }
    },
  );

  /// Loads the next page of verified businesses and appends unique entries.
  Future<bool> loadMoreBusinesses() => _loadMoreTab<BusinessItem>(
    state: businessesState,
    fetcher: fetchBusinessesPage,
    onSuccessCache: (items) async {
      _normalizeProductsBusinessNames();
      if (AppDatabase.instance.isOpen) {
        await _persistBusinessesToCache(items);
      }
    },
  );

  /// Refreshes page 1 of official brands and caches them on success.
  @override
  Future<bool> refreshBrands() => _refreshTab<BrandItem>(
    state: brandsState,
    fetcher: fetchBrandsPage,
    onSuccessCache: _cacheBrandsList,
  );

  /// Loads the next page of official brands and appends unique entries.
  Future<bool> loadMoreBrands() => _loadMoreTab<BrandItem>(
    state: brandsState,
    fetcher: fetchBrandsPage,
    onSuccessCache: _cacheBrandsList,
  );

  Future<void> _cacheBrandsList(List<BrandItem> items) async {
    if (!AppDatabase.instance.isOpen) {
      return;
    }
    await AppDatabase.instance.cacheBrands(
      items
          .map(
            (b) => {
              'id': b.id,
              'name': b.name,
              'category': b.tag,
              'country': b.country,
              'countryFlag': b.countryFlag,
            },
          )
          .toList(),
    );
  }

  Future<bool> _refreshTab<T>({
    required PaginatedTabState<T> state,
    required Future<ParsedPage<T>?> Function(int page) fetcher,
    Future<void> Function(List<T> items)? onSuccessCache,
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

    final future = () async {
      var success = false;
      try {
        final parsed = await fetcher(1);
        if (generation != state._generation) {
          return false;
        }

        if (parsed != null) {
          success = true;
          state._error = null;
          state._lastSyncTime = DateTime.now();
          _lastSyncTime = state._lastSyncTime;
          _syncError = null;

          if (!parsed.isNotModified) {
            final deduped = _dedupeList(parsed.items, state.idSelector);
            final isUnchanged =
                state._items.isNotEmpty &&
                _areItemsEquivalent(state._items, deduped, state);

            state._currentPage = parsed.currentPage;
            state._lastPage = math.max(parsed.currentPage, parsed.lastPage);
            state._perPage = parsed.perPage;
            state._total = parsed.total;

            if (!isUnchanged) {
              state._items = deduped;
              if (onSuccessCache != null) {
                try {
                  await onSuccessCache(state._items);
                } catch (_) {}
              }
            }
          }
        } else {
          const msg =
              'Could not connect to server. Check your network connection or DNS settings.';
          state._error = msg;
          if (identical(state, productsState) || !_hasAttemptedSync) {
            _syncError = msg;
          }
        }
      } catch (e) {
        if (generation != state._generation) {
          return false;
        }
        final msg = e.toString();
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
    Future<void> Function(List<T> items)? onSuccessCache,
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
            if (onSuccessCache != null) {
              try {
                await onSuccessCache(state._items);
              } catch (_) {}
            }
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
