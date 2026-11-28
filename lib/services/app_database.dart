import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/services/database/app_database_schema.dart';
import 'package:layatanahi_mobile/services/database/user_session.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

export 'package:layatanahi_mobile/services/database/user_session.dart';

part 'database/app_database_catalog_mixin.dart';
part 'database/app_database_commerce_mixin.dart';
part 'database/app_database_orders_mixin.dart';
part 'database/app_database_session_mixin.dart';

abstract class _AppDatabaseBase {
  String _currentUserId = 'default_user';
  String _currentLanguageCode = 'en';

  Future<Database> get database;
}

/// Central SQLite Database Service for Layatanahi.
///
/// Stores user sessions, preferences, catalog caches, notifications, messages,
/// drafts, shipment info, orders, and payments, partitioned by
/// `[currentUserId]` and `[currentLanguageCode]`.
class AppDatabase extends _AppDatabaseBase
    with
        _AppDatabaseSessionMixin,
        _AppDatabaseCatalogMixin,
        _AppDatabaseCommerceMixin,
        _AppDatabaseOrdersMixin {
  /// Singleton instance of [AppDatabase].
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  Database? _db;

  /// Currently active user ID for data partitioning.
  String get currentUserId => _currentUserId;

  /// Currently active language code for data partitioning.
  String get currentLanguageCode => _currentLanguageCode;

  /// Updates active user and language partition.
  void setSession({String? userId, String? languageCode}) {
    if (userId != null && userId.isNotEmpty) {
      _currentUserId = userId;
    }
    if (languageCode != null && languageCode.isNotEmpty) {
      _currentLanguageCode = languageCode;
    }
  }

  /// Whether the SQLite database is currently open.
  bool get isOpen => _db != null && _db!.isOpen;

  /// Returns an open SQLite [Database], initializing on demand.
  @override
  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    _db = await init();
    return _db!;
  }

  /// Opens or initializes the SQLite database engine and applies schema
  /// upgrades.
  Future<Database> init({String? dbName, String? directoryPath}) async {
    final name = dbName ?? 'layatanahi_v1.db';

    if (!kIsWeb &&
        (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    if (name == inMemoryDatabasePath) {
      _db = await openDatabase(
        inMemoryDatabasePath,
        version: 1,
        onCreate: createAppDatabaseSchema,
      );
      await _db!.execute(
        'CREATE TABLE IF NOT EXISTS app_preferences (key TEXT PRIMARY KEY, value TEXT)',
      );
      return _db!;
    }

    final dbPath = await _resolveDatabasePath(name, directoryPath);
    final dir = Directory(p.dirname(dbPath));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: createAppDatabaseSchema,
    );
    await ensureAppDatabaseUpgrades(db);
    _db = db;
    return _db!;
  }

  Future<String> _resolveDatabasePath(
    String name,
    String? directoryPath,
  ) async {
    if (directoryPath != null) {
      return p.join(directoryPath, name);
    }
    try {
      if (!kIsWeb &&
          (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
        final appDocDir = await getApplicationSupportDirectory();
        return p.join(appDocDir.path, name);
      }
      final databasesPath = await getDatabasesPath();
      return p.join(databasesPath, name);
    } catch (_) {
      final tmp = Directory.systemTemp.createTempSync('layatanahi_db_');
      return p.join(tmp.path, name);
    }
  }

  /// Clears cache tables for the active user and language partition.
  Future<void> clearCurrentPartition() async {
    final db = await database;
    final args = [_currentUserId, _currentLanguageCode];
    const partitionedTables = [
      'cached_products',
      'cached_categories',
      'cached_businesses',
      'cached_brands',
      'cached_notifications',
      'cached_messages',
      'draft_messages',
      'cached_orders',
      'cached_payments',
    ];
    for (final table in partitionedTables) {
      await db.delete(
        table,
        where: 'user_id = ? AND language_code = ?',
        whereArgs: args,
      );
    }
  }

  /// Clears a specific cached product by [productId].
  Future<void> clearCachedProduct(String productId) async {
    final db = await database;
    await db.delete('cached_products', where: 'id = ?', whereArgs: [productId]);
  }

  /// Clears all cached products across all partitions.
  Future<void> clearCachedProducts() async {
    final db = await database;
    await db.delete('cached_products');
  }

  /// Closes the open SQLite database handle (useful in tests).
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
