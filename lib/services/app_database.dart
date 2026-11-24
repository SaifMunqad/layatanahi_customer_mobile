import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Data class representing an authenticated user session in SQLite.
class UserSession {
  final String userId;
  final String? authToken;
  final String? refreshToken;
  final String userName;
  final String userEmail;
  final String userPhone;
  final String? avatarUrl;
  final bool isActive;
  final int createdAt;
  final int updatedAt;

  const UserSession({
    required this.userId,
    this.authToken,
    this.refreshToken,
    this.userName = 'Guest User',
    this.userEmail = '',
    this.userPhone = '',
    this.avatarUrl,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'auth_token': authToken,
        'refresh_token': refreshToken,
        'user_name': userName,
        'user_email': userEmail,
        'user_phone': userPhone,
        'avatar_url': avatarUrl,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory UserSession.fromMap(Map<String, dynamic> map) => UserSession(
        userId: map['user_id'] as String,
        authToken: map['auth_token'] as String?,
        refreshToken: map['refresh_token'] as String?,
        userName: map['user_name'] as String? ?? 'User',
        userEmail: map['user_email'] as String? ?? '',
        userPhone: map['user_phone'] as String? ?? '',
        avatarUrl: map['avatar_url'] as String?,
        isActive: (map['is_active'] as int?) == 1,
        createdAt: map['created_at'] as int? ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt: map['updated_at'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      );
}

/// Central SQLite Database Service for Layatanahi.
///
/// Features:
/// - Persistent local caching for all incoming system schemes and data.
/// - Stores user sessions (auth tokens/keys), user settings, businesses, brands,
///   products, notifications, messages, drafts, shipment info, orders, and payments.
/// - Full multi-user and multi-language partition support:
///   Every record is bound to [currentUserId] and [currentLanguageCode].
///   Switching accounts or changing languages automatically switches data partitions.
/// - Cross-platform compatibility: Supports Android, iOS, Linux, macOS, Windows,
///   and headless unit test runners seamlessly via `sqflite_common_ffi`.
class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  Database? _db;
  String _currentUserId = 'default_user';
  String _currentLanguageCode = 'en';

  /// Currently active user ID for data partitioning.
  String get currentUserId => _currentUserId;

  /// Currently active language code for data partitioning.
  String get currentLanguageCode => _currentLanguageCode;

  /// Updates active user and language partition.
  void setSession({String? userId, String? languageCode}) {
    if (userId != null && userId.isNotEmpty) _currentUserId = userId;
    if (languageCode != null && languageCode.isNotEmpty) {
      _currentLanguageCode = languageCode;
    }
  }

  /// Whether the SQLite database is currently open.
  bool get isOpen => _db != null && _db!.isOpen;

  /// Initializes the SQLite database engine and runs migrations.
  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await init();
    return _db!;
  }

  Future<Database> init({String? dbName, String? directoryPath}) async {
    final name = dbName ?? 'layatanahi_v1.db';

    // FFI initialization for desktop and headless unit tests
    if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    if (name == inMemoryDatabasePath) {
      _db = await openDatabase(
        inMemoryDatabasePath,
        version: 1,
        onCreate: _onCreate,
      );
      await _db!.execute('CREATE TABLE IF NOT EXISTS app_preferences (key TEXT PRIMARY KEY, value TEXT)');
      return _db!;
    }

    String dbPath;
    if (directoryPath != null) {
      dbPath = p.join(directoryPath, name);
    } else {
      try {
        if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
          final appDocDir = await getApplicationSupportDirectory();
          dbPath = p.join(appDocDir.path, name);
        } else {
          final databasesPath = await getDatabasesPath();
          dbPath = p.join(databasesPath, name);
        }
      } catch (_) {
        final tmp = Directory.systemTemp.createTempSync('layatanahi_db_');
        dbPath = p.join(tmp.path, name);
      }
    }

    // Ensure directory exists
    final dir = Directory(p.dirname(dbPath));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
    );
    await db.execute('CREATE TABLE IF NOT EXISTS app_preferences (key TEXT PRIMARY KEY, value TEXT)');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_categories (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        title TEXT,
        count TEXT,
        image_url TEXT,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_categories_lookup ON cached_categories(user_id, language_code)');
    try {
      await db.execute('ALTER TABLE cached_products ADD COLUMN stock_id INTEGER');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_products ADD COLUMN encoded_stock_id TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_products ADD COLUMN available_quantity INTEGER');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_orders ADD COLUMN payment_method TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_orders ADD COLUMN payment_url TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_brands ADD COLUMN country TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_brands ADD COLUMN country_flag TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_orders ADD COLUMN payment_expires_at TEXT');
    } catch (_) {}
    try {
      await db.execute('ALTER TABLE cached_orders ADD COLUMN invoice_id TEXT');
    } catch (_) {}
    try {
      // Purge any legacy mock products that were cached in previous versions
      await db.delete('cached_products', where: "id LIKE 'p%'");
    } catch (_) {}
    _db = db;
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. User Sessions (Auth Keys & Tokens)
    await db.execute('''
      CREATE TABLE user_sessions (
        user_id TEXT PRIMARY KEY,
        auth_token TEXT,
        refresh_token TEXT,
        user_name TEXT,
        user_email TEXT,
        user_phone TEXT,
        avatar_url TEXT,
        is_active INTEGER DEFAULT 0,
        created_at INTEGER,
        updated_at INTEGER
      )
    ''');

    // 2. User Settings & Preferences
    await db.execute('''
      CREATE TABLE user_settings (
        user_id TEXT,
        language_code TEXT,
        theme_mode TEXT DEFAULT 'system',
        notification_prefs_json TEXT,
        updated_at INTEGER,
        PRIMARY KEY (user_id, language_code)
      )
    ''');

    // 3. Cached Businesses & Branches
    await db.execute('''
      CREATE TABLE cached_businesses (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        name TEXT,
        category TEXT,
        rating REAL,
        verified INTEGER,
        avatar_url TEXT,
        cover_url TEXT,
        description TEXT,
        address TEXT,
        phone TEXT,
        whatsapp TEXT,
        telegram TEXT,
        website TEXT,
        branches_json TEXT,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 4. Cached Categories
    await db.execute('''
      CREATE TABLE cached_categories (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        title TEXT,
        count TEXT,
        image_url TEXT,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 5. Cached Brands
    await db.execute('''
      CREATE TABLE cached_brands (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        name TEXT,
        logo_url TEXT,
        category TEXT,
        country TEXT,
        country_flag TEXT,
        product_count INTEGER,
        featured INTEGER,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 6. Cached Products
    await db.execute('''
      CREATE TABLE cached_products (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        name TEXT,
        model TEXT,
        seller_business TEXT,
        brand TEXT,
        seller_avatar_url TEXT,
        price TEXT,
        old_price TEXT,
        image_url TEXT,
        images_json TEXT,
        category TEXT,
        description TEXT,
        attributes_json TEXT,
        rating REAL,
        reviews_count INTEGER,
        stock_id INTEGER,
        encoded_stock_id TEXT,
        available_quantity INTEGER,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 6. Cached Notifications
    await db.execute('''
      CREATE TABLE cached_notifications (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        title TEXT,
        body TEXT,
        timestamp TEXT,
        category TEXT,
        icon_code INTEGER,
        is_read INTEGER DEFAULT 0,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 7. Cached Messages & Branch Threads
    await db.execute('''
      CREATE TABLE cached_messages (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        branch_id TEXT,
        business_name TEXT,
        branch_location TEXT,
        text TEXT,
        is_user INTEGER,
        timestamp TEXT,
        created_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 8. Draft Messages
    await db.execute('''
      CREATE TABLE draft_messages (
        branch_id TEXT,
        user_id TEXT,
        language_code TEXT,
        draft_text TEXT,
        updated_at INTEGER,
        PRIMARY KEY (branch_id, user_id, language_code)
      )
    ''');

    // 9. Shipment Info / Addresses
    await db.execute('''
      CREATE TABLE cached_shipment_addresses (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        recipient_name TEXT,
        phone_number TEXT,
        province TEXT,
        city TEXT,
        street_address TEXT,
        tag TEXT,
        is_default INTEGER DEFAULT 0,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 10. Orders
    await db.execute('''
      CREATE TABLE cached_orders (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        order_number TEXT,
        business_name TEXT,
        branch_name TEXT,
        order_status TEXT,
        payment_status TEXT,
        payment_method TEXT,
        payment_url TEXT,
        payment_expires_at TEXT,
        invoice_id TEXT,
        total_price TEXT,
        order_date TEXT,
        business_avatar_url TEXT,
        items_json TEXT,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 11. Payments
    await db.execute('''
      CREATE TABLE cached_payments (
        id TEXT,
        user_id TEXT,
        language_code TEXT,
        order_id TEXT,
        business_name TEXT,
        branch_name TEXT,
        amount TEXT,
        payment_status TEXT,
        payment_method TEXT,
        date TEXT,
        cached_at INTEGER,
        PRIMARY KEY (id, user_id, language_code)
      )
    ''');

    // 12. Persistent Image Cache Index
    await db.execute('''
      CREATE TABLE cached_images (
        url TEXT PRIMARY KEY,
        local_path TEXT,
        file_size INTEGER,
        cached_at INTEGER,
        last_accessed_at INTEGER
      )
    ''');

    // Indices for ultra-fast partition lookups
    await db.execute('CREATE INDEX idx_products_lookup ON cached_products(user_id, language_code, category)');
    await db.execute('CREATE INDEX idx_categories_lookup ON cached_categories(user_id, language_code)');
    await db.execute('CREATE INDEX idx_businesses_lookup ON cached_businesses(user_id, language_code)');
    await db.execute('CREATE INDEX idx_brands_lookup ON cached_brands(user_id, language_code)');
    await db.execute('CREATE INDEX idx_notifications_lookup ON cached_notifications(user_id, language_code)');
    await db.execute('CREATE INDEX idx_messages_lookup ON cached_messages(user_id, language_code, branch_id)');
    await db.execute('CREATE INDEX idx_orders_lookup ON cached_orders(user_id, language_code)');
    await db.execute('CREATE INDEX idx_payments_lookup ON cached_payments(user_id, language_code)');
    await db.execute('CREATE INDEX idx_shipment_lookup ON cached_shipment_addresses(user_id, language_code)');
    await db.execute('CREATE INDEX idx_images_lru ON cached_images(last_accessed_at)');
  }

  // -------------------------------------------------------------------------
  // App Preferences (Language, Themes, Decoupled Mobile State)
  // -------------------------------------------------------------------------
  Future<void> savePreference(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_preferences',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getPreference(String key) async {
    final db = await database;
    final res = await db.query(
      'app_preferences',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (res.isEmpty) return null;
    return res.first['value']?.toString();
  }

  // -------------------------------------------------------------------------
  // Session & Auth Operations
  // -------------------------------------------------------------------------
  Future<void> saveUserSession(UserSession session) async {
    final db = await database;
    await db.transaction((txn) async {
      if (session.isActive) {
        // Set all other sessions to inactive
        await txn.update('user_sessions', {'is_active': 0});
      }
      await txn.insert(
        'user_sessions',
        session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
    _currentUserId = session.userId;
  }

  Future<UserSession?> getActiveUserSession() async {
    final db = await database;
    final res = await db.query(
      'user_sessions',
      where: 'is_active = 1',
      limit: 1,
    );
    if (res.isEmpty) return null;
    return UserSession.fromMap(res.first);
  }

  /// Signs out: deletes all stored sessions and purges user-specific cached
  /// data so no stale credentials or private account records remain on device.
  Future<void> signOutAllSessions() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('user_sessions');
      await txn.delete('user_settings');
      await txn.delete('cached_orders');
      await txn.delete('cached_payments');
      await txn.delete('cached_shipment_addresses');
      await txn.delete('cached_messages');
      await txn.delete('draft_messages');
      await txn.delete('cached_notifications');
    });
    _currentUserId = 'default_user';
  }

  /// Signs out only [userId]: deletes that user's row in `user_sessions` and
  /// user-partitioned cache records without disturbing other saved accounts.
  Future<void> signOutUserSession(String userId) async {
    final clean = userId.trim();
    if (clean.isEmpty) return;
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('user_sessions', where: 'user_id = ?', whereArgs: [clean]);
      await txn.delete('user_settings', where: 'user_id = ?', whereArgs: [clean]);
      await txn.delete('cached_orders', where: 'user_id = ?', whereArgs: [clean]);
      await txn.delete('cached_payments', where: 'user_id = ?', whereArgs: [clean]);
      await txn.delete('cached_shipment_addresses', where: 'user_id = ?', whereArgs: [clean]);
      await txn.delete('cached_messages', where: 'user_id = ?', whereArgs: [clean]);
      await txn.delete('draft_messages', where: 'user_id = ?', whereArgs: [clean]);
      await txn.delete('cached_notifications', where: 'user_id = ?', whereArgs: [clean]);
    });
    if (_currentUserId == clean) {
      _currentUserId = 'default_user';
    }
  }

  Future<List<UserSession>> getAllUserSessions() async {
    final db = await database;
    final res = await db.query('user_sessions', orderBy: 'updated_at DESC');
    return res.map(UserSession.fromMap).toList();
  }

  Future<void> switchUser(String userId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update('user_sessions', {'is_active': 0});
      await txn.update(
        'user_sessions',
        {'is_active': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
    _currentUserId = userId;
  }

  // -------------------------------------------------------------------------
  // User Settings
  // -------------------------------------------------------------------------
  Future<void> saveUserSettings({
    required String themeMode,
    String? notificationPrefsJson,
  }) async {
    final db = await database;
    await db.insert(
      'user_settings',
      {
        'user_id': _currentUserId,
        'language_code': _currentLanguageCode,
        'theme_mode': themeMode,
        'notification_prefs_json': notificationPrefsJson,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getUserSettings() async {
    final db = await database;
    final res = await db.query(
      'user_settings',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      limit: 1,
    );
    if (res.isEmpty) return null;
    return res.first;
  }

  // -------------------------------------------------------------------------
  // Cached Products
  // -------------------------------------------------------------------------
  Future<void> cacheProducts(List<Map<String, dynamic>> products) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final p in products) {
      batch.insert(
        'cached_products',
        {
          'id': p['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'name': p['name'],
          'model': p['model'],
          'seller_business': p['sellerBusiness'],
          'brand': p['brand'] ?? '',
          'seller_avatar_url': p['sellerAvatarUrl'],
          'price': p['price'],
          'old_price': p['oldPrice'],
          'image_url': p['imageUrl'],
          'images_json': p['images'] != null ? jsonEncode(p['images']) : '[]',
          'category': p['category'] ?? '',
          'description': p['description'] ?? '',
          'attributes_json': p['attributes'] != null ? jsonEncode(p['attributes']) : '{}',
          'rating': (p['rating'] as num?)?.toDouble() ?? 5.0,
          'reviews_count': p['reviewsCount'] ?? 0,
          'stock_id': p['stock_id'] is num ? (p['stock_id'] as num).toInt() : int.tryParse(p['stock_id']?.toString() ?? ''),
          'encoded_stock_id': p['encoded_stock_id']?.toString(),
          'available_quantity': p['available_quantity'] is num ? (p['available_quantity'] as num).toInt() : int.tryParse(p['available_quantity']?.toString() ?? ''),
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedProducts({String? category}) async {
    final db = await database;
    String? where = 'user_id = ? AND language_code = ?';
    List<dynamic> args = [_currentUserId, _currentLanguageCode];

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

    return res.map((r) {
      final map = Map<String, dynamic>.from(r);
      if (map['images_json'] != null) {
        map['images'] = (jsonDecode(map['images_json'] as String) as List).cast<String>();
      }
      if (map['attributes_json'] != null) {
        map['attributes'] = (jsonDecode(map['attributes_json'] as String) as Map).cast<String, String>();
      }
      return map;
    }).toList();
  }

  // -------------------------------------------------------------------------
  // Cached Businesses
  // -------------------------------------------------------------------------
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
          'branches_json': b['branches'] != null ? jsonEncode(b['branches']) : '[]',
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedBusinesses() async {
    final db = await database;
    final res = await db.query(
      'cached_businesses',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'rating DESC',
    );
    return res;
  }

  // -------------------------------------------------------------------------
  // Cached Categories
  // -------------------------------------------------------------------------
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

  Future<List<Map<String, dynamic>>> getCachedCategories() async {
    final db = await database;
    final res = await db.query(
      'cached_categories',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
    return res;
  }

  // -------------------------------------------------------------------------
  // Cached Brands
  // -------------------------------------------------------------------------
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

  Future<List<Map<String, dynamic>>> getCachedBrands() async {
    final db = await database;
    final res = await db.query(
      'cached_brands',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'featured DESC, product_count DESC',
    );
    return res;
  }

  // -------------------------------------------------------------------------
  // Cached Notifications
  // -------------------------------------------------------------------------
  Future<void> cacheNotifications(List<Map<String, dynamic>> notifications) async {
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

  Future<List<Map<String, dynamic>>> getCachedNotifications() async {
    final db = await database;
    return await db.query(
      'cached_notifications',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
  }

  Future<void> markNotificationRead(String id, bool isRead) async {
    final db = await database;
    await db.update(
      'cached_notifications',
      {'is_read': isRead ? 1 : 0},
      where: 'id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [id, _currentUserId, _currentLanguageCode],
    );
  }

  // -------------------------------------------------------------------------
  // Messages & Draft Messages
  // -------------------------------------------------------------------------
  Future<void> cacheMessage(Map<String, dynamic> msg) async {
    final db = await database;
    await db.insert(
      'cached_messages',
      {
        'id': msg['id'],
        'user_id': _currentUserId,
        'language_code': _currentLanguageCode,
        'branch_id': msg['branchId'],
        'business_name': msg['businessName'],
        'branch_location': msg['branchLocation'],
        'text': msg['text'],
        'is_user': msg['isUser'] == true ? 1 : 0,
        'timestamp': msg['timestamp'],
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getCachedMessages(String branchId) async {
    final db = await database;
    return await db.query(
      'cached_messages',
      where: 'user_id = ? AND language_code = ? AND branch_id = ?',
      whereArgs: [_currentUserId, _currentLanguageCode, branchId],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> saveDraftMessage(String branchId, String draftText) async {
    final db = await database;
    if (draftText.trim().isEmpty) {
      await clearDraftMessage(branchId);
      return;
    }
    await db.insert(
      'draft_messages',
      {
        'branch_id': branchId,
        'user_id': _currentUserId,
        'language_code': _currentLanguageCode,
        'draft_text': draftText,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getDraftMessage(String branchId) async {
    final db = await database;
    final res = await db.query(
      'draft_messages',
      columns: ['draft_text'],
      where: 'branch_id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [branchId, _currentUserId, _currentLanguageCode],
      limit: 1,
    );
    if (res.isEmpty) return null;
    return res.first['draft_text'] as String?;
  }

  Future<void> clearDraftMessage(String branchId) async {
    final db = await database;
    await db.delete(
      'draft_messages',
      where: 'branch_id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [branchId, _currentUserId, _currentLanguageCode],
    );
  }

  // -------------------------------------------------------------------------
  // Shipment Addresses
  // -------------------------------------------------------------------------
  Future<void> saveShipmentAddress(Map<String, dynamic> addr) async {
    final db = await database;
    await db.transaction((txn) async {
      if (addr['isDefault'] == true || addr['is_default'] == 1) {
        await txn.update(
          'cached_shipment_addresses',
          {'is_default': 0},
          where: 'user_id = ? AND language_code = ?',
          whereArgs: [_currentUserId, _currentLanguageCode],
        );
      }
      await txn.insert(
        'cached_shipment_addresses',
        {
          'id': addr['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'recipient_name': addr['recipientName'] ?? addr['recipient_name'],
          'phone_number': addr['phoneNumber'] ?? addr['phone_number'],
          'province': addr['province'],
          'city': addr['city'],
          'street_address': addr['streetAddress'] ?? addr['street_address'],
          'tag': addr['tag'],
          'is_default': (addr['isDefault'] == true || addr['is_default'] == 1) ? 1 : 0,
          'cached_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<List<Map<String, dynamic>>> getShipmentAddresses() async {
    final db = await database;
    return await db.query(
      'cached_shipment_addresses',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'is_default DESC, cached_at DESC',
    );
  }

  Future<void> deleteShipmentAddress(String id) async {
    final db = await database;
    await db.delete(
      'cached_shipment_addresses',
      where: 'id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [id, _currentUserId, _currentLanguageCode],
    );
  }

  Future<void> setDefaultShipmentAddress(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'cached_shipment_addresses',
        {'is_default': 0},
        where: 'user_id = ? AND language_code = ?',
        whereArgs: [_currentUserId, _currentLanguageCode],
      );
      await txn.update(
        'cached_shipment_addresses',
        {'is_default': 1},
        where: 'id = ? AND user_id = ? AND language_code = ?',
        whereArgs: [id, _currentUserId, _currentLanguageCode],
      );
    });
  }

  // -------------------------------------------------------------------------
  // Cached Orders & Payments
  // -------------------------------------------------------------------------
  Future<void> cacheOrders(List<Map<String, dynamic>> orders) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final o in orders) {
      batch.insert(
        'cached_orders',
        {
          'id': o['id']?.toString(),
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'order_number': o['orderNumber'] ?? o['order_number'],
          'business_name': o['businessName'] ?? o['business_name'] ?? 'Layatanahi Store',
          'branch_name': o['branchName'] ?? o['branch_name'] ?? 'Main Branch',
          'order_status': o['orderStatus'] ?? o['order_status'] ?? 'processing',
          'payment_status': o['paymentStatus'] ?? o['payment_status'] ?? 'unpaid',
          'payment_method': o['paymentMethod'] ?? o['payment_method'],
          'payment_url': o['paymentUrl'] ?? o['payment_url'],
          'payment_expires_at': o['paymentExpiresAt'] ?? o['payment_expires_at'],
          'invoice_id': o['invoiceId']?.toString() ?? o['invoice_id']?.toString(),
          'total_price': o['totalPrice']?.toString() ?? o['total_price']?.toString(),
          'order_date': o['orderDate']?.toString() ?? o['order_date']?.toString(),
          'business_avatar_url': o['businessAvatarUrl'] ?? o['business_avatar_url'],
          'items_json': o['items'] != null ? jsonEncode(o['items']) : '[]',
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> saveOrUpdateOrder(Map<String, dynamic> o) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(
      'cached_orders',
      {
        'id': o['id']?.toString() ?? now.toString(),
        'user_id': _currentUserId,
        'language_code': _currentLanguageCode,
        'order_number': o['orderNumber'] ?? o['order_number'],
        'business_name': o['businessName'] ?? o['business_name'] ?? 'Layatanahi Store',
        'branch_name': o['branchName'] ?? o['branch_name'] ?? 'Main Branch',
        'order_status': o['orderStatus'] ?? o['order_status'] ?? 'processing',
        'payment_status': o['paymentStatus'] ?? o['payment_status'] ?? 'unpaid',
        'payment_method': o['paymentMethod'] ?? o['payment_method'],
        'payment_url': o['paymentUrl'] ?? o['payment_url'],
        'payment_expires_at': o['paymentExpiresAt'] ?? o['payment_expires_at'],
        'invoice_id': o['invoiceId']?.toString() ?? o['invoice_id']?.toString(),
        'total_price': o['totalPrice']?.toString() ?? o['total_price']?.toString() ?? '0',
        'order_date': o['orderDate']?.toString() ?? o['order_date']?.toString() ?? DateTime.now().toIso8601String(),
        'business_avatar_url': o['businessAvatarUrl'] ?? o['business_avatar_url'],
        'items_json': o['items'] != null ? (o['items'] is String ? o['items'] : jsonEncode(o['items'])) : '[]',
        'cached_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateOrderPaymentStatus(String orderId, String paymentStatus) async {
    final db = await database;
    await db.update(
      'cached_orders',
      {'payment_status': paymentStatus},
      where: '(id = ? OR order_number = ?) AND user_id = ? AND language_code = ?',
      whereArgs: [orderId, orderId, _currentUserId, _currentLanguageCode],
    );
  }

  Future<List<Map<String, dynamic>>> getCachedOrders() async {
    final db = await database;
    final res = await db.query(
      'cached_orders',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
    return res.map((r) {
      final map = Map<String, dynamic>.from(r);
      if (map['items_json'] != null) {
        try {
          map['items'] = jsonDecode(map['items_json'] as String);
        } catch (_) {}
      }
      return map;
    }).toList();
  }

  Future<void> cachePayments(List<Map<String, dynamic>> payments) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final p in payments) {
      batch.insert(
        'cached_payments',
        {
          'id': p['id'],
          'user_id': _currentUserId,
          'language_code': _currentLanguageCode,
          'order_id': p['orderId'] ?? p['order_id'],
          'business_name': p['businessName'] ?? p['business_name'],
          'branch_name': p['branchName'] ?? p['branch_name'],
          'amount': p['amount'],
          'payment_status': p['paymentStatus'] ?? p['payment_status'],
          'payment_method': p['paymentMethod'] ?? p['payment_method'],
          'date': p['date'],
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getCachedPayments() async {
    final db = await database;
    return await db.query(
      'cached_payments',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'cached_at DESC',
    );
  }

  // -------------------------------------------------------------------------
  // Partition and Cache Cleanup
  // -------------------------------------------------------------------------
  /// Clears cache for current user and language partition.
  Future<void> clearCurrentPartition() async {
    final db = await database;
    final args = [_currentUserId, _currentLanguageCode];
    await db.delete('cached_products', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('cached_categories', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('cached_businesses', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('cached_brands', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('cached_notifications', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('cached_messages', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('draft_messages', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('cached_orders', where: 'user_id = ? AND language_code = ?', whereArgs: args);
    await db.delete('cached_payments', where: 'user_id = ? AND language_code = ?', whereArgs: args);
  }

  /// Clears a specific cached product by ID.
  Future<void> clearCachedProduct(String productId) async {
    final db = await database;
    await db.delete('cached_products', where: 'id = ?', whereArgs: [productId]);
  }

  /// Clears all cached products across all partitions.
  Future<void> clearCachedProducts() async {
    final db = await database;
    await db.delete('cached_products');
  }

  /// Closes database handle (useful for testing).
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
