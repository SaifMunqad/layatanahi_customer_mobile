part of '../app_database.dart';

/// Cached order and payment table operations for [AppDatabase].
mixin _AppDatabaseOrdersMixin on _AppDatabaseBase {
  Map<String, Object?> _orderRowValues(
    Map<String, dynamic> o,
    int now, {
    required bool defaultMissing,
  }) => {
    'id': o['id']?.toString() ?? now.toString(),
    'user_id': _currentUserId,
    'language_code': _currentLanguageCode,
    'order_number': o['orderNumber'] ?? o['order_number'],
    'business_name':
        o['businessName'] ?? o['business_name'] ?? 'Layatanahi Store',
    'branch_name': o['branchName'] ?? o['branch_name'] ?? 'Main Branch',
    'order_status': o['orderStatus'] ?? o['order_status'] ?? 'processing',
    'payment_status': o['paymentStatus'] ?? o['payment_status'] ?? 'unpaid',
    'payment_method': o['paymentMethod'] ?? o['payment_method'],
    'payment_url': o['paymentUrl'] ?? o['payment_url'],
    'payment_expires_at': o['paymentExpiresAt'] ?? o['payment_expires_at'],
    'invoice_id': o['invoiceId']?.toString() ?? o['invoice_id']?.toString(),
    'total_price':
        o['totalPrice']?.toString() ??
        o['total_price']?.toString() ??
        (defaultMissing ? '0' : null),
    'order_date':
        o['orderDate']?.toString() ??
        o['order_date']?.toString() ??
        (defaultMissing ? DateTime.now().toIso8601String() : null),
    'business_avatar_url': o['businessAvatarUrl'] ?? o['business_avatar_url'],
    'items_json': o['items'] != null
        ? (o['items'] is String ? o['items'] : jsonEncode(o['items']))
        : '[]',
    'raw_json': jsonEncode(o),
    'cached_at': now,
  };

  /// Caches a batch of [orders], optionally clearing the active partition first.
  Future<void> cacheOrders(
    List<Map<String, dynamic>> orders, {
    bool replacePartition = false,
  }) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    if (replacePartition) {
      batch.delete(
        'cached_orders',
        where: 'user_id = ? AND language_code = ?',
        whereArgs: [_currentUserId, _currentLanguageCode],
      );
    }

    for (final o in orders) {
      batch.insert(
        'cached_orders',
        _orderRowValues(o, now, defaultMissing: false),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Inserts or updates a single cached order [o].
  Future<void> saveOrUpdateOrder(Map<String, dynamic> o) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(
      'cached_orders',
      _orderRowValues(o, now, defaultMissing: true),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Updates the `payment_status` column for any order matching [orderId]
  /// (`id`, `order_number`, or `invoice_id`).
  Future<void> updateOrderPaymentStatus(
    String orderId,
    String paymentStatus,
  ) async {
    final db = await database;
    await db.update(
      'cached_orders',
      {'payment_status': paymentStatus},
      where:
          '(id = ? OR order_number = ? OR invoice_id = ?) AND user_id = ? AND language_code = ?',
      whereArgs: [
        orderId,
        orderId,
        orderId,
        _currentUserId,
        _currentLanguageCode,
      ],
    );
  }

  /// Returns cached orders for the active partition, restoring `raw_json`
  /// while preserving column-level status updates.
  Future<List<Map<String, dynamic>>> getCachedOrders() async {
    final db = await database;
    final res = await db.query(
      'cached_orders',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
    return res.map((row) {
      final map = Map<String, dynamic>.from(row);
      if (map['raw_json'] is String &&
          (map['raw_json'] as String).isNotEmpty) {
        try {
          final decoded = jsonDecode(map['raw_json'] as String);
          if (decoded is Map) {
            final merged = Map<String, dynamic>.from(decoded);
            if (map['payment_status'] != null) {
              merged['payment_status'] = map['payment_status'];
            }
            if (map['order_status'] != null && merged['order_status'] == null) {
              merged['order_status'] = map['order_status'];
            }
            return merged;
          }
        } catch (_) {}
      }
      if (map['items_json'] != null) {
        try {
          map['items'] = jsonDecode(map['items_json'] as String);
        } catch (_) {}
      }
      return map;
    }).toList();
  }

  /// Caches a batch of [payments], optionally replacing the partition first.
  Future<void> cachePayments(
    List<Map<String, dynamic>> payments, {
    bool replacePartition = false,
  }) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    if (replacePartition) {
      batch.delete(
        'cached_payments',
        where: 'user_id = ? AND language_code = ?',
        whereArgs: [_currentUserId, _currentLanguageCode],
      );
    }

    for (final p in payments) {
      batch.insert(
        'cached_payments',
        {
          'id':
              p['id']?.toString() ??
              p['transaction_id']?.toString() ??
              now.toString(),
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'order_id':
              p['orderId']?.toString() ?? p['order_id']?.toString() ?? '',
          'business_name':
              p['businessName'] ?? p['business_name'] ?? 'Layatanahi Store',
          'branch_name': p['branchName'] ?? p['branch_name'] ?? 'Main Branch',
          'amount':
              p['amount']?.toString() ?? p['grand_total']?.toString() ?? '0',
          'payment_status':
              p['paymentStatus'] ??
              p['payment_status'] ??
              p['status'] ??
              'pending',
          'payment_method':
              p['paymentMethod'] ?? p['payment_method'] ?? 'HesabPay',
          'date': p['date']?.toString() ?? DateTime.now().toIso8601String(),
          'raw_json': jsonEncode(p),
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Returns cached payments for the active partition.
  Future<List<Map<String, dynamic>>> getCachedPayments() async {
    final db = await database;
    final res = await db.query(
      'cached_payments',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
    return res.map((row) {
      final map = Map<String, dynamic>.from(row);
      if (map['raw_json'] is String &&
          (map['raw_json'] as String).isNotEmpty) {
        try {
          final decoded = jsonDecode(map['raw_json'] as String);
          if (decoded is Map) {
            return Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }
      return map;
    }).toList();
  }

  /// Deletes cached payment rows whose identifiers are in [ids].
  Future<void> deleteCachedPaymentsByIds(List<String> ids) async {
    final cleanIds =
        ids.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
    if (cleanIds.isEmpty) {
      return;
    }
    final db = await database;
    final placeholders = List.filled(cleanIds.length, '?').join(',');
    await db.delete(
      'cached_payments',
      where: 'id IN ($placeholders) AND user_id = ? AND language_code = ?',
      whereArgs: [...cleanIds, _currentUserId, _currentLanguageCode],
    );
  }
}
