part of '../app_data_manager.dart';

/// Business resolution and detail/branch hydration operations for
/// [AppDataManager].
mixin _AppDataBusinessesMixin on _AppDataManagerBase {
  /// Resolves the best matching [BusinessItem] for [product] from cache.
  BusinessItem resolveBusinessForProduct(Product product) =>
      resolveBusinessForCachedProduct(product, businessesState._items);

  /// Resolves full business details and branches for [initial] from the
  /// cached `/v1/customer/businesses` directory (or refreshes the directory
  /// once when numeric IDs have not been synced yet).
  ///
  /// Note: The backend does not expose `/v1/customer/businesses/{id}` or
  /// `/v1/customer/businesses/{id}/branches`; business metadata and nested
  /// `branches` are returned directly from `GET /v1/customer/businesses`.
  Future<BusinessItem> fetchBusinessDetail(BusinessItem initial) async {
    BusinessItem? findMatch(List<BusinessItem> list) {
      for (final b in list) {
        if (initial.id.isNotEmpty && b.id == initial.id) {
          return b;
        }
      }
      final targetName = initial.name.toLowerCase().trim();
      if (targetName.isNotEmpty) {
        for (final b in list) {
          if (b.name.toLowerCase().trim() == targetName) {
            return b;
          }
        }
      }
      return null;
    }

    bool hasRealBranches(BusinessItem b) =>
        b.branches.any((br) => br.id.isNotEmpty && !br.id.startsWith('fallback_'));

    var matched = findMatch(businessesState._items);
    final isNumericId = int.tryParse(initial.id.trim()) != null;

    if ((matched == null || (!hasRealBranches(matched) && !hasRealBranches(initial))) &&
        isNumericId &&
        !businessesState.hasAttemptedSync) {
      await refreshBusinesses();
      matched = findMatch(businessesState._items);
    }

    if (matched == null) {
      return initial;
    }

    final preferredBranches =
        hasRealBranches(matched) || initial.branches.isEmpty
            ? matched.branches
            : initial.branches;

    return matched.copyWith(
      icon: initial.icon,
      branches: preferredBranches,
    );
  }
}
