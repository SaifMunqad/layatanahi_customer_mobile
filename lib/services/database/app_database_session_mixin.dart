part of '../app_database.dart';

/// App preferences, user sessions, and user settings operations for
/// [AppDatabase].
mixin _AppDatabaseSessionMixin on _AppDatabaseBase {
  /// Persists a global key/value [value] under [key] in `app_preferences`.
  Future<void> savePreference(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_preferences',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Reads a global preference by [key] from `app_preferences`.
  Future<String?> getPreference(String key) async {
    final db = await database;
    final res = await db.query(
      'app_preferences',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (res.isEmpty) {
      return null;
    }
    return res.first['value']?.toString();
  }

  /// Inserts or replaces [session] and switches the active partition user.
  Future<void> saveUserSession(UserSession session) async {
    final db = await database;
    await db.transaction((txn) async {
      if (session.isActive) {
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

  /// Returns the currently active [UserSession] if one is flagged active.
  Future<UserSession?> getActiveUserSession() async {
    final db = await database;
    final res = await db.query(
      'user_sessions',
      where: 'is_active = 1',
      limit: 1,
    );
    if (res.isEmpty) {
      return null;
    }
    return UserSession.fromMap(res.first);
  }

  /// Deletes all stored sessions and user-specific cached tables on full
  /// sign-out so no private records remain on device.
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

  /// Signs out only [userId], deleting that user's session and private
  /// partitioned caches without disturbing other saved accounts.
  Future<void> signOutUserSession(String userId) async {
    final clean = userId.trim();
    if (clean.isEmpty) {
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'user_sessions',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
      await txn.delete(
        'user_settings',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
      await txn.delete(
        'cached_orders',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
      await txn.delete(
        'cached_payments',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
      await txn.delete(
        'cached_shipment_addresses',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
      await txn.delete(
        'cached_messages',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
      await txn.delete(
        'draft_messages',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
      await txn.delete(
        'cached_notifications',
        where: 'user_id = ?',
        whereArgs: [clean],
      );
    });
    if (_currentUserId == clean) {
      _currentUserId = 'default_user';
    }
  }

  /// Returns all stored [UserSession] rows ordered by most recently updated.
  Future<List<UserSession>> getAllUserSessions() async {
    final db = await database;
    final res = await db.query('user_sessions', orderBy: 'updated_at DESC');
    return res.map(UserSession.fromMap).toList();
  }

  /// Marks [userId] as the sole active session in SQLite and updates partition.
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

  /// Persists theme mode and serialized notification preferences for the active
  /// `(userId, languageCode)` partition.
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

  /// Fetches the user settings row for the active partition, or `null`.
  Future<Map<String, dynamic>?> getUserSettings() async {
    final db = await database;
    final res = await db.query(
      'user_settings',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      limit: 1,
    );
    if (res.isEmpty) {
      return null;
    }
    return res.first;
  }
}
