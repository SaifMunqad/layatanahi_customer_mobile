part of '../customer_notification_service.dart';

/// Handles REST feed pagination, 7-day offline caching, unread count sync,
/// read/delete mutations, and customer notification preferences.
mixin _CustomerNotificationFeedMixin on _CustomerNotificationServiceBase {
  /// Loads cached notifications from [AppCacheStore] for instant offline/cold-start
  /// badge and inbox rendering.
  Future<void> loadCachedNotifications() async {
    if (!AppController.instance.isLoggedIn ||
        !AppCacheStore.instance.isInitialized) {
      return;
    }
    final startUserId = _activeUserId;
    final startLocale = _activeLocale;
    try {
      final result = await AppCacheStore.instance.read(
        scope: CacheScope.user,
        key: AppCacheStore.keyNotifications,
        locale: startLocale,
        userId: startUserId,
        policy: CachePolicy.userData,
      );
      if (result == null ||
          result.envelope.data is! Map ||
          !AppController.instance.isLoggedIn ||
          _activeUserId != startUserId ||
          _activeLocale != startLocale) {
        return;
      }
      final map = Map<String, dynamic>.from(result.envelope.data as Map);
      final cachedUnread = (map['unreadCount'] as num?)?.toInt();
      if (cachedUnread != null) {
        _unreadCount = cachedUnread;
      }
      if (map['hasMore'] is bool) {
        _hasMoreFeed = map['hasMore'] as bool;
      }
      final rawItems = map['items'];
      if (rawItems is List && _feed.isEmpty) {
        final decoded = rawItems
            .whereType<Map>()
            .map(
              (m) => CustomerNotificationItem.fromJson(
                m.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
            .toList();
        _feed
          ..clear()
          ..addAll(decoded);
        _currentPage = 1;
      }
      notifyListeners();
    } catch (_) {}
  }

  @override
  Future<void> _persistNotificationsCache() async {
    if (!AppController.instance.isLoggedIn ||
        !AppCacheStore.instance.isInitialized) {
      return;
    }
    try {
      await AppCacheStore.instance.write(
        scope: CacheScope.user,
        key: AppCacheStore.keyNotifications,
        locale: _activeLocale,
        userId: _activeUserId,
        data: <String, dynamic>{
          'unreadCount': _unreadCount,
          'hasMore': _hasMoreFeed,
          'items': _feed.take(30).map((n) => n.toJson()).toList(),
        },
      );
    } catch (_) {}
  }

  /// Fetches unread notification count (`GET /api/v1/customer/notifications/count`).
  @override
  Future<int> fetchUnreadCount() async {
    if (!AppController.instance.isLoggedIn) {
      return 0;
    }
    final startUserId = _activeUserId;
    try {
      final res = await ApiService.instance.get(
        '/v1/customer/notifications/count',
      );
      if (!AppController.instance.isLoggedIn || _activeUserId != startUserId) {
        return _unreadCount;
      }
      if (res.isSuccess && res.data is Map) {
        final root = res.data as Map;
        final data = root['data'] is Map ? root['data'] as Map : root;
        final raw =
            data['unreadCount'] ?? data['unread_count'] ?? root['unreadCount'];
        final count = raw is num
            ? raw.toInt()
            : int.tryParse(raw?.toString() ?? '');
        if (count != null) {
          _unreadCount = count;
          unawaited(_persistNotificationsCache());
          notifyListeners();
        }
      }
    } catch (_) {}
    return _unreadCount;
  }

  /// Fetches customer notifications feed (`GET /api/v1/customer/notifications/feed`).
  Future<void> fetchFeed({
    int page = 1,
    int perPage = 20,
    String? category,
    String? section,
    int afterId = 0,
    bool append = false,
  }) async {
    if (!AppController.instance.isLoggedIn) {
      _feed.clear();
      _unreadCount = 0;
      notifyListeners();
      return;
    }

    if (append) {
      if (_isLoadingMore || !_hasMoreFeed) {
        return;
      }
      _isLoadingMore = true;
    } else {
      _isLoadingFeed = true;
    }
    notifyListeners();

    final startUserId = _activeUserId;
    final startLocale = _activeLocale;
    try {
      final query = <String, dynamic>{
        'per_page': perPage,
        'page': page,
        'after_id': afterId,
      };
      if (category != null && category.trim().isNotEmpty && category != 'all') {
        query['category'] = category.trim();
      }
      if (section != null && section.trim().isNotEmpty) {
        query['section'] = section.trim();
      }

      final res = await ApiService.instance.get(
        '/v1/customer/notifications/feed',
        query: query,
      );

      if (!AppController.instance.isLoggedIn ||
          _activeUserId != startUserId ||
          _activeLocale != startLocale) {
        return;
      }

      if (res.isSuccess && res.data is Map) {
        final root = res.data as Map;
        final rawUnread =
            root['unreadCount'] ??
            (root['data'] is Map ? (root['data'] as Map)['unreadCount'] : null);
        if (rawUnread is num) {
          _unreadCount = rawUnread.toInt();
        }

        List<dynamic>? rawList;
        Map<String, dynamic>? meta;

        if (root['data'] is List) {
          rawList = root['data'] as List;
          if (root['meta'] is Map) {
            meta = Map<String, dynamic>.from(root['meta'] as Map);
          }
        } else if (root['data'] is Map) {
          final inner = root['data'] as Map;
          if (inner['notifications'] is List) {
            rawList = inner['notifications'] as List;
          } else if (inner['data'] is List) {
            rawList = inner['data'] as List;
          } else if (inner['items'] is List) {
            rawList = inner['items'] as List;
          }
          if (inner['meta'] is Map) {
            meta = Map<String, dynamic>.from(inner['meta'] as Map);
          } else {
            meta = Map<String, dynamic>.from(inner);
          }
        } else if (root['notifications'] is List) {
          rawList = root['notifications'] as List;
        }

        final parsed = (rawList ?? const [])
            .whereType<Map>()
            .map(
              (m) => CustomerNotificationItem.fromJson(
                m.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
            .toList();

        if (!append) {
          _feed
            ..clear()
            ..addAll(parsed);
          _currentPage = 1;
        } else {
          for (final item in parsed) {
            if (!_feed.any((existing) => existing.id == item.id)) {
              _feed.add(item);
            }
          }
          _currentPage = page;
        }

        final currentP = (meta?['current_page'] as num?)?.toInt() ?? page;
        final lastP = (meta?['last_page'] as num?)?.toInt();
        if (lastP != null) {
          _hasMoreFeed = currentP < lastP;
        } else {
          _hasMoreFeed = parsed.length >= perPage;
        }

        final isUnfilteredFirstPage =
            !append &&
            page == 1 &&
            afterId == 0 &&
            (category == null || category.trim().isEmpty || category == 'all') &&
            (section == null || section.trim().isEmpty);
        if (isUnfilteredFirstPage) {
          await _persistNotificationsCache();
        }
      }
    } catch (e) {
      debugPrint('Customer notification feed fetch failed: $e');
    } finally {
      _isLoadingFeed = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Marks a single notification read (`PATCH /api/v1/customer/notifications/{notification}/view`).
  @override
  Future<bool> markAsRead(int notificationId) async {
    final idx = _feed.indexWhere((n) => n.id == notificationId);
    final wasUnread = idx != -1 && !_feed[idx].isRead;
    if (idx != -1) {
      _feed[idx] = _feed[idx].copyWith(isRead: true);
      if (wasUnread && _unreadCount > 0) {
        _unreadCount -= 1;
      }
      unawaited(_persistNotificationsCache());
      notifyListeners();
    }

    if (!AppController.instance.isLoggedIn) {
      return false;
    }

    try {
      final res = await ApiService.instance.patch(
        '/v1/customer/notifications/$notificationId/view',
      );
      if (res.isSuccess && res.data is Map) {
        _syncUnreadFromMap(res.data as Map);
        unawaited(_persistNotificationsCache());
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Marks all notifications read (`PATCH /api/v1/customer/notifications/view-all`).
  Future<bool> markAllAsRead() async {
    for (var i = 0; i < _feed.length; i++) {
      if (!_feed[i].isRead) {
        _feed[i] = _feed[i].copyWith(isRead: true);
      }
    }
    _unreadCount = 0;
    unawaited(_persistNotificationsCache());
    notifyListeners();

    if (!AppController.instance.isLoggedIn) {
      return false;
    }
    try {
      final res = await ApiService.instance.patch(
        '/v1/customer/notifications/view-all',
      );
      if (res.isSuccess && res.data is Map) {
        _syncUnreadFromMap(res.data as Map);
        unawaited(_persistNotificationsCache());
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Deletes a single notification (`DELETE /api/v1/customer/notifications/{notification}`).
  Future<bool> deleteNotification(int notificationId) async {
    final removedIndex = _feed.indexWhere((n) => n.id == notificationId);
    CustomerNotificationItem? removedItem;
    if (removedIndex != -1) {
      removedItem = _feed.removeAt(removedIndex);
      if (!removedItem.isRead && _unreadCount > 0) {
        _unreadCount -= 1;
      }
      unawaited(_persistNotificationsCache());
      notifyListeners();
    }

    if (!AppController.instance.isLoggedIn) {
      return false;
    }
    try {
      final res = await ApiService.instance.delete(
        '/v1/customer/notifications/$notificationId',
      );
      if (res.isSuccess) {
        if (res.data is Map) {
          _syncUnreadFromMap(res.data as Map);
        }
        unawaited(_persistNotificationsCache());
        return true;
      }
    } catch (_) {}

    if (removedItem != null) {
      _feed.insert(removedIndex, removedItem);
      if (!removedItem.isRead) {
        _unreadCount += 1;
      }
      unawaited(_persistNotificationsCache());
      notifyListeners();
    }
    return false;
  }

  /// Deletes all read notifications (`DELETE /api/v1/customer/notifications/read`).
  Future<bool> deleteAllRead() async {
    _feed.removeWhere((n) => n.isRead);
    unawaited(_persistNotificationsCache());
    notifyListeners();

    if (!AppController.instance.isLoggedIn) {
      return false;
    }
    try {
      final res = await ApiService.instance.delete(
        '/v1/customer/notifications/read',
      );
      if (res.isSuccess && res.data is Map) {
        _syncUnreadFromMap(res.data as Map);
        unawaited(_persistNotificationsCache());
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Fetches notification preferences (`GET /api/v1/customer/notifications/preferences`).
  Future<
    ({
      List<CustomerNotificationPreferenceItem> preferences,
      List<String> categories,
      String? errorMessage,
    })
  >
  fetchPreferences() async {
    final res = await ApiService.instance.get(
      '/v1/customer/notifications/preferences',
    );
    if (!res.isSuccess) {
      return (
        preferences: const <CustomerNotificationPreferenceItem>[],
        categories: CustomerNotificationI18n.customerCategories,
        errorMessage: res.message ?? 'Failed to load notification preferences',
      );
    }

    final root = res.data is Map ? res.data as Map : const {};
    final data = root['data'] is Map ? root['data'] as Map : root;

    final rawCategories = (data['categories'] ?? root['categories']) as List?;
    final categories = <String>[];
    if (rawCategories != null) {
      for (final c in rawCategories) {
        final slug = c is Map
            ? c['key']?.toString() ?? c['category']?.toString()
            : c?.toString();
        if (slug != null && slug.trim().isNotEmpty) {
          categories.add(slug.trim().toLowerCase());
        }
      }
    }
    if (categories.isEmpty) {
      categories.addAll(CustomerNotificationI18n.customerCategories);
    }

    final rawPrefs = (data['preferences'] ?? root['preferences']) as List?;
    final prefs = <CustomerNotificationPreferenceItem>[];
    if (rawPrefs != null) {
      for (final p in rawPrefs) {
        if (p is Map) {
          prefs.add(
            CustomerNotificationPreferenceItem.fromJson(
              p.map((k, v) => MapEntry(k.toString(), v)),
            ),
          );
        }
      }
    }

    for (final cat in categories) {
      if (!prefs.any((p) => p.category.toLowerCase() == cat)) {
        prefs.add(CustomerNotificationPreferenceItem(category: cat));
      }
    }

    return (preferences: prefs, categories: categories, errorMessage: null);
  }

  /// Updates notification preferences (`PUT /api/v1/customer/notifications/preferences`).
  Future<ApiResponse> updatePreferences(
    List<CustomerNotificationPreferenceItem> preferences,
  ) {
    return ApiService.instance.put(
      '/v1/customer/notifications/preferences',
      body: {'preferences': preferences.map((p) => p.toJson()).toList()},
    );
  }

  void _syncUnreadFromMap(Map root) {
    final data = root['data'] is Map ? root['data'] as Map : root;
    final rawUnread = data['unreadCount'] ?? root['unreadCount'];
    if (rawUnread is num) {
      _unreadCount = rawUnread.toInt();
      notifyListeners();
    }
  }
}
