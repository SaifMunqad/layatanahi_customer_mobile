part of '../app_data_manager.dart';

/// Customer payment history synchronization and expiry pruning for
/// [AppDataManager].
mixin _AppDataPaymentsMixin on _AppDataManagerBase {
  /// Removes payments whose timed HesabPay window finished or whose order is
  /// no longer shown on the server, and clears expired payment links on orders.
  @override
  Future<bool> pruneExpiredAndOrphanedPayments({bool notify = true}) async {
    var ordersChanged = false;
    var paymentsChanged = false;
    final expiredOrderKeys = <String>{};

    for (var i = 0; i < _orders.length; i++) {
      final o = _orders[i];
      final payStatus =
          (o['payment_status'] ?? '').toString().toLowerCase().trim();
      if (payStatus == 'paid' || payStatus == 'completed') {
        continue;
      }

      final rawExp = o['payment_expires_at'] ?? o['expires_at'];
      if (rawExp != null && rawExp.toString().trim().isNotEmpty) {
        final exp = DateTime.tryParse(rawExp.toString());
        if (exp != null && DateTime.now().isAfter(exp)) {
          final updated = _stripPaymentLink(o);
          _orders[i] = updated;
          ordersChanged = true;
          if (o['id'] != null) {
            expiredOrderKeys.add(o['id'].toString());
          }
          if (o['invoice_id'] != null) {
            expiredOrderKeys.add(o['invoice_id'].toString());
          }
        }
      }
    }

    final filteredPayments = <Map<String, dynamic>>[];
    for (final p in _payments) {
      if (isPaymentExpiredRecord(p)) {
        if (p['order_id'] != null) {
          expiredOrderKeys.add(p['order_id'].toString());
        }
        if (p['invoice_id'] != null) {
          expiredOrderKeys.add(p['invoice_id'].toString());
        }
        paymentsChanged = true;
        continue;
      }

      if (p['order_missing'] == true) {
        paymentsChanged = true;
        continue;
      }

      if (_hasSyncedOrdersFromServer &&
          !doesPaymentMatchOrderList(p, _orders)) {
        final pStatus = (p['payment_status'] ?? p['status'] ?? '')
            .toString()
            .toLowerCase()
            .trim();
        final isSettled =
            pStatus == 'paid' ||
            pStatus == 'completed' ||
            pStatus == 'refunded';
        if (_ordersLastPage <= 1 || !isSettled) {
          paymentsChanged = true;
          continue;
        }
      }
      filteredPayments.add(p);
    }

    if (expiredOrderKeys.isNotEmpty) {
      for (var i = 0; i < _orders.length; i++) {
        final o = _orders[i];
        final matchesKey =
            expiredOrderKeys.contains(o['id']?.toString()) ||
            expiredOrderKeys.contains(o['invoice_id']?.toString());
        if (matchesKey &&
            (o.containsKey('payment_url') ||
                o.containsKey('payment_expires_at') ||
                o.containsKey('session_id'))) {
          _orders[i] = _stripPaymentLink(o);
          ordersChanged = true;
        }
      }
    }

    if (filteredPayments.length != _payments.length) {
      final removedCount = _payments.length - filteredPayments.length;
      _payments = filteredPayments;
      _paymentsTotal = math.max(_payments.length, _paymentsTotal - removedCount);
      if (_paymentsLastPage <= 1) {
        _paymentsTotal = _payments.length;
      }
      paymentsChanged = true;
    }

    if (ordersChanged) {
      await _persistOrdersToCache();
    }
    if (paymentsChanged) {
      await _persistPaymentsToCache();
    }

    final changed = ordersChanged || paymentsChanged;
    if (changed && notify) {
      notifyListeners();
    }
    return changed;
  }

  Map<String, dynamic> _stripPaymentLink(Map<String, dynamic> order) =>
      Map<String, dynamic>.from(order)
        ..remove('payment_url')
        ..remove('payment_expires_at')
        ..remove('expires_at')
        ..remove('session_id');

  /// Fetches customer payment/invoice history from `/v1/customer/payments`.
  @override
  Future<List<Map<String, dynamic>>> fetchUserPayments({
    int page = 1,
    int perPage = 15,
    String? status,
    String? search,
    bool append = false,
    bool forceRefresh = false,
  }) async {
    if (!AppController.instance.isLoggedIn) {
      return _payments;
    }

    try {
      final isUnfiltered =
          (status == null || status.isEmpty || status == 'All') &&
          (search == null || search.trim().isEmpty);
      final query = <String, dynamic>{
        'per_page': perPage.clamp(1, 50),
        'page': page,
        if (status != null && status.trim().isNotEmpty && status != 'All')
          'status': status.trim(),
        if (search != null && search.trim().isNotEmpty)
          'search': search.trim(),
      };

      final canSendConditional =
          page == 1 &&
          !append &&
          !forceRefresh &&
          isUnfiltered &&
          _payments.isNotEmpty &&
          _etags[AppCacheStore.keyPayments] != null;

      final payRes = await ApiService.instance.get(
        '/v1/customer/payments',
        query: query,
        headers: canSendConditional
            ? {'If-None-Match': _etags[AppCacheStore.keyPayments]!}
            : null,
      );

      if (payRes.statusCode == 304 && AppController.instance.isLoggedIn) {
        _recordValidation(
          AppCacheStore.keyPayments,
          etag: payRes.etag ?? _etags[AppCacheStore.keyPayments],
        );
        if (AppCacheStore.instance.isInitialized) {
          await AppCacheStore.instance.touchValidation(
            scope: CacheScope.user,
            key: AppCacheStore.keyPayments,
            locale: _activeLocale,
            userId: _activeUserId,
            etag: payRes.etag,
          );
        }
        notifyListeners();
        return _payments;
      }

      if (payRes.isSuccess &&
          payRes.data != null &&
          AppController.instance.isLoggedIn) {
        final parsed = parsePaginatedPayload<Map<String, dynamic>>(
          payRes.data,
          requestedPage: page,
          alternateListKey: 'payments',
          itemParser: normalizePaymentMap,
          etag: payRes.etag,
        );

        if (parsed != null) {
          _paymentsCurrentPage = parsed.currentPage;
          _paymentsLastPage = math.max(parsed.currentPage, parsed.lastPage);
          _paymentsPerPage = parsed.perPage > 0 ? parsed.perPage : perPage;
          _paymentsTotal = parsed.total;

          if (append && page > 1) {
            final existingIds = _payments
                .map((e) => e['id']?.toString() ?? '')
                .where((id) => id.isNotEmpty)
                .toSet();
            for (final item in parsed.items) {
              final id = item['id']?.toString() ?? '';
              if (id.isEmpty || existingIds.add(id)) {
                _payments.add(item);
              }
            }
          } else {
            _payments = List<Map<String, dynamic>>.from(parsed.items);
          }

          await pruneExpiredAndOrphanedPayments(notify: false);
          _syncPaidStatusesToOrders();

          if (page == 1 && isUnfiltered) {
            if (payRes.etag != null && payRes.etag!.trim().isNotEmpty) {
              _etags[AppCacheStore.keyPayments] = payRes.etag!.trim();
            } else {
              _etags.remove(AppCacheStore.keyPayments);
            }
            _recordValidation(AppCacheStore.keyPayments, etag: payRes.etag);
            await _persistPaymentsToCache(etag: payRes.etag);
          }
          notifyListeners();
        }
      }
    } catch (e, stack) {
      AppLogService.instance.logError(
        'Fetch customer payments failed: $e',
        error: e,
        stackTrace: stack,
        tag: 'AppDataManager',
      );
    }
    return _payments;
  }

  void _syncPaidStatusesToOrders() {
    for (final item in _payments) {
      final ordId =
          item['order_id'] ?? item['order_number'] ?? item['invoice_id'];
      if (ordId == null) {
        continue;
      }
      final pStatus = item['payment_status']?.toString().toLowerCase() ?? '';
      if (pStatus == 'paid' || pStatus == 'completed') {
        for (var i = 0; i < _orders.length; i++) {
          if (_orders[i]['id']?.toString() == ordId.toString() ||
              _orders[i]['order_number']?.toString() == ordId.toString() ||
              _orders[i]['invoice_id']?.toString() == ordId.toString()) {
            _orders[i]['payment_status'] = 'paid';
            _orders[i]['can_pay'] = false;
          }
        }
      }
    }
  }
}
