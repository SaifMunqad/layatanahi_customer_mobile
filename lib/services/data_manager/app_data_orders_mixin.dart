part of '../app_data_manager.dart';

/// Customer order fetching, detail, tracking, cancellation, and mutation
/// operations for [AppDataManager].
mixin _AppDataOrdersMixin on _AppDataManagerBase {
  /// Fetches customer orders from `/v1/customer/orders`.
  @override
  Future<List<Map<String, dynamic>>> fetchUserOrders({
    int page = 1,
    int perPage = 15,
    String? status,
    bool append = false,
    bool forceRefresh = false,
  }) async {
    if (!AppController.instance.isLoggedIn) {
      return _orders;
    }

    try {
      final isUnfilteredAll =
          status == null ||
          status.isEmpty ||
          status == 'All' ||
          status == 'all';
      final query = <String, dynamic>{
        'per_page': perPage.clamp(1, 50),
        'page': page,
        if (status != null && status.trim().isNotEmpty && status != 'All')
          'status': status.trim(),
      };

      final canSendConditional =
          page == 1 &&
          !append &&
          !forceRefresh &&
          isUnfilteredAll &&
          _orders.isNotEmpty &&
          _etags[AppCacheStore.keyOrders] != null;

      final orderRes = await ApiService.instance.get(
        '/v1/customer/orders',
        query: query,
        headers: canSendConditional
            ? {'If-None-Match': _etags[AppCacheStore.keyOrders]!}
            : null,
      );

      if (orderRes.statusCode == 304 && AppController.instance.isLoggedIn) {
        _hasSyncedOrdersFromServer = true;
        _recordValidation(
          AppCacheStore.keyOrders,
          etag: orderRes.etag ?? _etags[AppCacheStore.keyOrders],
        );
        if (AppCacheStore.instance.isInitialized) {
          await AppCacheStore.instance.touchValidation(
            scope: CacheScope.user,
            key: AppCacheStore.keyOrders,
            locale: _activeLocale,
            userId: _activeUserId,
            etag: orderRes.etag,
          );
        }
        notifyListeners();
        return _orders;
      }

      if (orderRes.isSuccess &&
          orderRes.data != null &&
          AppController.instance.isLoggedIn) {
        final parsed = parsePaginatedPayload<Map<String, dynamic>>(
          orderRes.data,
          requestedPage: page,
          alternateListKey: 'orders',
          itemParser: normalizeOrderMap,
          etag: orderRes.etag,
        );

        if (parsed != null) {
          _ordersCurrentPage = parsed.currentPage;
          _ordersLastPage = math.max(parsed.currentPage, parsed.lastPage);
          _ordersPerPage = parsed.perPage > 0 ? parsed.perPage : perPage;
          _ordersTotal = parsed.total;

          if (append && page > 1) {
            final existingIds = _orders
                .map((e) => e['id']?.toString() ?? '')
                .where((id) => id.isNotEmpty)
                .toSet();
            for (final item in parsed.items) {
              final id = item['id']?.toString() ?? '';
              if (id.isEmpty || existingIds.add(id)) {
                _orders.add(item);
              }
            }
          } else {
            _orders = _mergeActiveOrderPaymentLinks(parsed.items);
          }

          if (page == 1 && isUnfilteredAll) {
            _hasSyncedOrdersFromServer = true;
            if (orderRes.etag != null && orderRes.etag!.trim().isNotEmpty) {
              _etags[AppCacheStore.keyOrders] = orderRes.etag!.trim();
            } else {
              _etags.remove(AppCacheStore.keyOrders);
            }
            _recordValidation(AppCacheStore.keyOrders, etag: orderRes.etag);
            await pruneExpiredAndOrphanedPayments(notify: false);
            await _persistOrdersToCache(etag: orderRes.etag);
          }
          notifyListeners();
        }
      }
    } catch (e, stack) {
      AppLogService.instance.logError(
        'Fetch customer orders failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
    return _orders;
  }

  List<Map<String, dynamic>> _mergeActiveOrderPaymentLinks(
    List<Map<String, dynamic>> incoming,
  ) {
    final prevLinksById = <String, Map<String, dynamic>>{};
    for (final prev in _orders) {
      final prevId = prev['id']?.toString() ?? '';
      final prevUrl = prev['payment_url']?.toString() ?? '';
      final prevExp = prev['payment_expires_at']?.toString() ?? '';
      if (prevId.isNotEmpty && prevUrl.isNotEmpty && prevExp.isNotEmpty) {
        final exp = DateTime.tryParse(prevExp);
        if (exp != null && DateTime.now().isBefore(exp)) {
          prevLinksById[prevId] = {
            'payment_url': prevUrl,
            'payment_expires_at': prevExp,
            if (prev['session_id'] != null) 'session_id': prev['session_id'],
          };
        }
      }
    }

    return incoming.map((item) {
      final id = item['id']?.toString() ?? '';
      final payStatus =
          (item['payment_status'] ?? '').toString().toLowerCase();
      final ordStatus = (item['order_status'] ?? '').toString().toLowerCase();
      final hasUrl = item['payment_url']?.toString().trim().isNotEmpty ?? false;
      final prevLink = prevLinksById[id];
      if (!hasUrl &&
          prevLink != null &&
          payStatus != 'paid' &&
          payStatus != 'completed' &&
          ordStatus != 'cancelled') {
        return {...item, ...prevLink};
      }
      return item;
    }).toList();
  }

  /// Fetches full detail for a specific customer order via
  /// `GET /v1/customer/orders/{orderId}`.
  Future<({bool success, Map<String, dynamic>? data, int statusCode, String? message})>
  fetchOrderDetail(int orderId) async {
    if (!AppController.instance.isLoggedIn) {
      return (
        success: false,
        data: null,
        statusCode: 401,
        message: 'Not signed in',
      );
    }
    try {
      final res = await ApiService.instance.get('/v1/customer/orders/$orderId');
      if (res.isSuccess && res.data is Map) {
        final root = Map<String, dynamic>.from(res.data as Map);
        final rawData = root['data'] is Map
            ? Map<String, dynamic>.from(root['data'] as Map)
            : root;
        final normalized = normalizeOrderMap(rawData);
        await saveOrUpdateOrder(normalized);
        return (
          success: true,
          data: normalized,
          statusCode: res.statusCode,
          message: res.message,
        );
      }
      return (
        success: false,
        data: null,
        statusCode: res.statusCode,
        message: res.message,
      );
    } catch (e) {
      return (
        success: false,
        data: null,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  /// Fetches delivery state & timeline via
  /// `GET /v1/customer/orders/{orderId}/tracking`.
  Future<({bool success, Map<String, dynamic>? data, int statusCode, String? message})>
  fetchOrderTracking(int orderId) async {
    if (!AppController.instance.isLoggedIn) {
      return (
        success: false,
        data: null,
        statusCode: 401,
        message: 'Not signed in',
      );
    }
    try {
      final res = await ApiService.instance.get(
        '/v1/customer/orders/$orderId/tracking',
      );
      if (res.isSuccess && res.data is Map) {
        final root = Map<String, dynamic>.from(res.data as Map);
        final rawData = root['data'] is Map
            ? Map<String, dynamic>.from(root['data'] as Map)
            : root;
        return (
          success: true,
          data: rawData,
          statusCode: res.statusCode,
          message: res.message,
        );
      }
      return (
        success: false,
        data: null,
        statusCode: res.statusCode,
        message: res.message,
      );
    } catch (e) {
      return (
        success: false,
        data: null,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  /// Cancels an eligible customer order via
  /// `POST /v1/customer/orders/{orderId}/cancel`.
  Future<({bool success, Map<String, dynamic>? data, int statusCode, String? message})>
  cancelOrder(int orderId) async {
    if (!AppController.instance.isLoggedIn) {
      return (
        success: false,
        data: null,
        statusCode: 401,
        message: 'Not signed in',
      );
    }
    try {
      final res = await ApiService.instance.post(
        '/v1/customer/orders/$orderId/cancel',
      );
      if (res.isSuccess) {
        Map<String, dynamic>? updated;
        var serverMsg = res.message;
        if (res.data is Map) {
          final root = Map<String, dynamic>.from(res.data as Map);
          serverMsg ??= root['message']?.toString();
          if (root['data'] is Map) {
            updated = normalizeOrderMap(
              Map<String, dynamic>.from(root['data'] as Map),
            );
          }
        }
        await saveOrUpdateOrder(
          updated ??
              {
                'id': orderId.toString(),
                'order_status': 'cancelled',
                'delivery_state': 'cancelled',
                'can_cancel': false,
                'can_pay': false,
              },
        );
        return (
          success: true,
          data: updated,
          statusCode: res.statusCode,
          message: serverMsg,
        );
      }
      return (
        success: false,
        data: null,
        statusCode: res.statusCode,
        message: res.message,
      );
    } catch (e) {
      return (
        success: false,
        data: null,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  /// Inserts or updates an order in memory and [AppCacheStore].
  @override
  Future<void> saveOrUpdateOrder(Map<String, dynamic> orderMap) async {
    final existingIdx = _orders.indexWhere(
      (o) =>
          (orderMap['id'] != null &&
              orderMap['id'].toString().isNotEmpty &&
              o['id']?.toString() == orderMap['id']?.toString()) ||
          (orderMap['order_number'] != null &&
              orderMap['order_number'].toString().isNotEmpty &&
              o['order_number']?.toString() ==
                  orderMap['order_number']?.toString()),
    );
    final merged = existingIdx >= 0
        ? {..._orders[existingIdx], ...orderMap}
        : Map<String, dynamic>.from(orderMap);
    if (existingIdx >= 0) {
      _orders[existingIdx] = merged;
    } else {
      _orders.insert(0, merged);
    }
    await _persistOrdersToCache();
    notifyListeners();
  }

  /// Updates the payment status of an order across memory, payments, and cache.
  Future<void> updateOrderPaymentStatus({
    required dynamic orderId,
    required bool isPaid,
    String? statusText,
  }) async {
    final status = statusText ?? (isPaid ? 'paid' : 'unpaid');
    final idStr = orderId.toString();
    var ordersChanged = false;
    var paymentsChanged = false;
    for (var i = 0; i < _orders.length; i++) {
      if (_orders[i]['id']?.toString() == idStr ||
          _orders[i]['order_number']?.toString() == idStr ||
          _orders[i]['invoice_id']?.toString() == idStr) {
        _orders[i]['payment_status'] = status;
        if (isPaid) {
          _orders[i]['can_pay'] = false;
        }
        ordersChanged = true;
      }
    }
    for (var i = 0; i < _payments.length; i++) {
      if (_payments[i]['order_id']?.toString() == idStr ||
          _payments[i]['order_number']?.toString() == idStr ||
          _payments[i]['invoice_id']?.toString() == idStr ||
          _payments[i]['id']?.toString() == idStr) {
        _payments[i]['payment_status'] = isPaid ? 'paid' : status;
        _payments[i]['status'] = isPaid ? 'paid' : status;
        if (isPaid) {
          _payments[i]['can_pay'] = false;
        }
        paymentsChanged = true;
      }
    }
    if (ordersChanged) {
      await _persistOrdersToCache();
    }
    if (paymentsChanged) {
      await _persistPaymentsToCache();
    }
    notifyListeners();
  }
}
