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
      final query = <String, dynamic>{
        'per_page': perPage.clamp(1, 50),
        'page': page,
        if (status != null && status.trim().isNotEmpty && status != 'All')
          'status': status.trim(),
      };

      final orderRes = await ApiService.instance.get(
        '/v1/customer/orders',
        query: query,
      );

      if (orderRes.isSuccess &&
          orderRes.data != null &&
          AppController.instance.isLoggedIn) {
        final parsed = parsePaginatedPayload<Map<String, dynamic>>(
          orderRes.data,
          requestedPage: page,
          alternateListKey: 'orders',
          itemParser: normalizeOrderMap,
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

          final isUnfilteredAll =
              status == null ||
              status.isEmpty ||
              status == 'All' ||
              status == 'all';
          if (page == 1 && isUnfilteredAll) {
            _hasSyncedOrdersFromServer = true;
            await pruneExpiredAndOrphanedPayments(notify: false);
          }

          if (AppDatabase.instance.isOpen && page == 1 && isUnfilteredAll) {
            await AppDatabase.instance.cacheOrders(
              _orders,
              replacePartition: true,
            );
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

  /// Inserts or updates an order in memory and local SQLite database.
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
    if (AppDatabase.instance.isOpen) {
      await AppDatabase.instance.saveOrUpdateOrder(merged);
    }
    notifyListeners();
  }

  /// Updates the payment status of an order across memory, payments, and SQLite.
  Future<void> updateOrderPaymentStatus({
    required dynamic orderId,
    required bool isPaid,
    String? statusText,
  }) async {
    final status = statusText ?? (isPaid ? 'paid' : 'unpaid');
    final idStr = orderId.toString();
    for (var i = 0; i < _orders.length; i++) {
      if (_orders[i]['id']?.toString() == idStr ||
          _orders[i]['order_number']?.toString() == idStr ||
          _orders[i]['invoice_id']?.toString() == idStr) {
        _orders[i]['payment_status'] = status;
        if (isPaid) {
          _orders[i]['can_pay'] = false;
        }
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
      }
    }
    if (AppDatabase.instance.isOpen) {
      await AppDatabase.instance.updateOrderPaymentStatus(idStr, status);
    }
    notifyListeners();
  }
}
