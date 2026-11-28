part of '../app_database.dart';

/// Storefront catalog and notification table operations for [AppDatabase].
mixin _AppDatabaseCatalogMixin on _AppDatabaseBase {
  /// Inserts or updates a batch of [products] in the active partition.
  Future<void> cacheProducts(List<Map<String, dynamic>> products) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final item in products) {
      batch.insert(
        'cached_products',
        {
          'id': item['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'name': item['name'],
          'model': item['model'],
          'seller_business': item['sellerBusiness'],
          'brand': item['brand'] ?? '',
          'seller_avatar_url': item['sellerAvatarUrl'],
          'price': item['price'],
          'old_price': item['oldPrice'],
          'image_url': item['imageUrl'],
          'images_json': item['images'] != null
              ? jsonEncode(item['images'])
              : '[]',
          'category': item['category'] ?? '',
          'description': item['description'] ?? '',
          'attributes_json': item['attributes'] != null
              ? jsonEncode(item['attributes'])
              : '{}',
          'rating': (item['rating'] as num?)?.toDouble() ?? 5.0,
          'reviews_count': item['reviewsCount'] ?? 0,
          'stock_id': item['stock_id'] is num
              ? (item['stock_id'] as num).toInt()
              : int.tryParse(item['stock_id']?.toString() ?? ''),
          'encoded_stock_id': item['encoded_stock_id']?.toString(),
          'available_quantity': item['available_quantity'] is num
              ? (item['available_quantity'] as num).toInt()
              : int.tryParse(item['available_quantity']?.toString() ?? ''),
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Queries cached product rows for the active partition, optionally filtered
  /// by [category].
  Future<List<Map<String, dynamic>>> getCachedProducts({
    String? category,
  }) async {
    final db = await database;
    var where = 'user_id = ? AND language_code = ?';
    final args = <dynamic>[_currentUserId, _currentLanguageCode];

    if (category != null && category.isNotEmpty) {
      where += ' AND category = ?';
      args.add(category);
    }

    final res = await db.query(
      'cached_products',
      where: where,
      whereArgs: args,
      orderBy: 'cached_at DESC',
    );

    return res.map((row) {
      final map = Map<String, dynamic>.from(row);
      if (map['images_json'] != null) {
        map['images'] =
            (jsonDecode(map['images_json'] as String) as List).cast<String>();
      }
      if (map['attributes_json'] != null) {
        map['attributes'] =
            (jsonDecode(map['attributes_json'] as String) as Map)
                .cast<String, String>();
      }
      return map;
    }).toList();
  }

  /// Inserts or updates a batch of [businesses] in the active partition.
  Future<void> cacheBusinesses(List<Map<String, dynamic>> businesses) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final b in businesses) {
      batch.insert(
        'cached_businesses',
        {
          'id': b['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'name': b['name'],
          'category': b['category'],
          'rating': (b['rating'] as num?)?.toDouble() ?? 5.0,
          'verified': b['isVerified'] == true ? 1 : 0,
          'avatar_url': b['avatarUrl'],
          'cover_url': b['coverUrl'],
          'description': b['description'],
          'address': b['address'],
          'phone': b['phone'],
          'whatsapp': b['whatsapp'],
          'telegram': b['telegram'],
          'website': b['website'],
          'branches_json': b['branches'] != null
              ? jsonEncode(b['branches'])
              : '[]',
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Returns cached business rows for the active partition ordered by rating.
  Future<List<Map<String, dynamic>>> getCachedBusinesses() async {
    final db = await database;
    return db.query(
      'cached_businesses',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'rating DESC',
    );
  }

  /// Inserts or updates [categories] in the active partition.
  Future<void> cacheCategories(List<Map<String, dynamic>> categories) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final c in categories) {
      batch.insert(
        'cached_categories',
        {
          'id': c['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'title': c['title'],
          'count': c['count'],
          'image_url': c['imageUrl'] ?? c['image_url'],
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Returns cached category rows for the active partition.
  Future<List<Map<String, dynamic>>> getCachedCategories() async {
    final db = await database;
    return db.query(
      'cached_categories',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
  }

  /// Inserts or updates [brands] in the active partition.
  Future<void> cacheBrands(List<Map<String, dynamic>> brands) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final b in brands) {
      batch.insert(
        'cached_brands',
        {
          'id': b['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'name': b['name'],
          'logo_url': b['logoUrl'],
          'category': b['category'],
          'country': b['country'] ?? '',
          'country_flag': b['countryFlag'] ?? '🌐',
          'product_count': b['productCount'] ?? 0,
          'featured': b['isFeatured'] == true ? 1 : 0,
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Returns cached brand rows for the active partition.
  Future<List<Map<String, dynamic>>> getCachedBrands() async {
    final db = await database;
    return db.query(
      'cached_brands',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'featured DESC, product_count DESC',
    );
  }

  /// Inserts or updates [notifications] in the active partition.
  Future<void> cacheNotifications(
    List<Map<String, dynamic>> notifications,
  ) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final n in notifications) {
      batch.insert(
        'cached_notifications',
        {
          'id': n['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'title': n['title'],
          'body': n['body'],
          'timestamp': n['timestamp'],
          'category': n['category'],
          'icon_code': n['iconCode'],
          'is_read': n['isRead'] == true ? 1 : 0,
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Returns cached notifications for the active partition.
  Future<List<Map<String, dynamic>>> getCachedNotifications() async {
    final db = await database;
    return db.query(
      'cached_notifications',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
  }

  /// Updates the read status of cached notification [id].
  Future<void> markNotificationRead(String id, bool isRead) async {
    final db = await database;
    await db.update(
      'cached_notifications',
      {'is_read': isRead ? 1 : 0},
      where: 'id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [id, _currentUserId, _currentLanguageCode],
    );
  }
}
