part of '../app_database.dart';

/// Messaging, draft, and shipment address cache operations for [AppDatabase].
mixin _AppDatabaseCommerceMixin on _AppDatabaseBase {
  /// Inserts or replaces a chat [msg] row in the active partition.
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

  /// Returns cached chat messages for [branchId] ordered chronologically.
  Future<List<Map<String, dynamic>>> getCachedMessages(String branchId) async {
    final db = await database;
    return db.query(
      'cached_messages',
      where: 'user_id = ? AND language_code = ? AND branch_id = ?',
      whereArgs: [_currentUserId, _currentLanguageCode, branchId],
      orderBy: 'created_at ASC',
    );
  }

  /// Saves or clears a composer [draftText] for [branchId].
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

  /// Returns the saved draft text for [branchId], if any.
  Future<String?> getDraftMessage(String branchId) async {
    final db = await database;
    final res = await db.query(
      'draft_messages',
      columns: ['draft_text'],
      where: 'branch_id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [branchId, _currentUserId, _currentLanguageCode],
      limit: 1,
    );
    if (res.isEmpty) {
      return null;
    }
    return res.first['draft_text'] as String?;
  }

  /// Removes any saved draft for [branchId].
  Future<void> clearDraftMessage(String branchId) async {
    final db = await database;
    await db.delete(
      'draft_messages',
      where: 'branch_id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [branchId, _currentUserId, _currentLanguageCode],
    );
  }

  /// Upserts a shipment [addr] in the active partition, clearing existing
  /// defaults if [addr] is marked default.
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
          'is_default':
              (addr['isDefault'] == true || addr['is_default'] == 1) ? 1 : 0,
          'cached_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  /// Returns saved shipment address rows ordered by default first.
  Future<List<Map<String, dynamic>>> getShipmentAddresses() async {
    final db = await database;
    return db.query(
      'cached_shipment_addresses',
      where: 'user_id = ? AND language_code = ?',
      whereArgs: [_currentUserId, _currentLanguageCode],
      orderBy: 'is_default DESC, cached_at DESC',
    );
  }

  /// Deletes the shipment address matching [id].
  Future<void> deleteShipmentAddress(String id) async {
    final db = await database;
    await db.delete(
      'cached_shipment_addresses',
      where: 'id = ? AND user_id = ? AND language_code = ?',
      whereArgs: [id, _currentUserId, _currentLanguageCode],
    );
  }

  /// Marks shipment address [id] as the default in the active partition.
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
}
