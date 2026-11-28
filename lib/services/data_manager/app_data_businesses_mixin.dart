part of '../app_data_manager.dart';

/// Business resolution and detail/branch hydration operations for
/// [AppDataManager].
mixin _AppDataBusinessesMixin on _AppDataManagerBase {
  /// Resolves the best matching [BusinessItem] for [product] from cache.
  BusinessItem resolveBusinessForProduct(Product product) =>
      resolveBusinessForCachedProduct(product, businessesState._items);

  /// Fetches full business details and branches for [initial] and updates the
  /// cached business list.
  Future<BusinessItem> fetchBusinessDetail(BusinessItem initial) async {
    var current = initial;
    final cachedBusinesses = businessesState._items;
    final existingIdx = cachedBusinesses.indexWhere(
      (b) =>
          (initial.id.isNotEmpty && b.id == initial.id) ||
          b.name.toLowerCase().trim() == initial.name.toLowerCase().trim(),
    );
    if (existingIdx >= 0 &&
        current.branches.isEmpty &&
        cachedBusinesses[existingIdx].branches.isNotEmpty) {
      current = cachedBusinesses[existingIdx];
    }

    if (current.id.isEmpty) {
      return current;
    }

    try {
      Map<String, dynamic>? detailMap;
      var rawBranchMaps = const <Map<String, dynamic>>[];

      final detailRes = await ApiService.instance.get(
        '/v1/customer/businesses/${current.id}',
      );
      if (detailRes.isSuccess && detailRes.data is Map) {
        final payload = detailRes.data as Map;
        detailMap = payload['data'] is Map
            ? Map<String, dynamic>.from(payload['data'] as Map)
            : Map<String, dynamic>.from(payload);
        rawBranchMaps = BusinessItem.extractBranchMaps(detailMap);
        if (rawBranchMaps.isEmpty) {
          rawBranchMaps = BusinessItem.extractBranchMaps(payload);
        }
      }

      if (rawBranchMaps.isEmpty) {
        final branchesRes = await ApiService.instance.get(
          '/v1/customer/businesses/${current.id}/branches',
        );
        if (branchesRes.isSuccess && branchesRes.data != null) {
          rawBranchMaps = BusinessItem.extractBranchMaps(branchesRes.data);
        }
      }

      var didUpdateFromServer = false;
      if (detailMap != null) {
        didUpdateFromServer = true;
        if (rawBranchMaps.isNotEmpty) {
          detailMap['branches'] = rawBranchMaps;
        }
        final parsed = BusinessItem.fromServerJson(detailMap);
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
        final updatedList = List<BusinessItem>.from(businessesState._items);
        updatedList[existingIdx] = current;
        businessesState._items = updatedList;
        businessesState._notify();
        if (AppDatabase.instance.isOpen) {
          try {
            await _persistBusinessesToCache(businessesState._items);
          } catch (_) {}
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Fetch business detail failed: $e');
    }

    return current;
  }
}
