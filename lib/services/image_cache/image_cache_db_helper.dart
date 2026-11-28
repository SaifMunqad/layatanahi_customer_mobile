import 'dart:io';

import 'package:layatanahi_mobile/services/app_database.dart';
import 'package:sqflite/sqflite.dart';

/// SQLite metadata and LRU eviction helpers for `AppImageCacheService`.
class ImageCacheDbHelper {
  ImageCacheDbHelper._();

  /// Records or replaces a cached image entry in SQLite `cached_images`.
  static Future<void> upsertEntry({
    required String url,
    required String localPath,
    required int fileSize,
    required int timestampMs,
  }) async {
    if (!AppDatabase.instance.isOpen) {
      return;
    }
    try {
      final db = await AppDatabase.instance.database;
      await db.insert('cached_images', {
        'url': url,
        'local_path': localPath,
        'file_size': fileSize,
        'cached_at': timestampMs,
        'last_accessed_at': timestampMs,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) {}
  }

  /// Evicts least-recently-used image files when adding [incomingBytes]
  /// would exceed [maxCacheSizeBytes].
  static Future<void> ensureCapacity({
    required int incomingBytes,
    required int maxCacheSizeBytes,
    required void Function(String url) onEvictMemory,
  }) async {
    if (!AppDatabase.instance.isOpen) {
      return;
    }
    try {
      final db = await AppDatabase.instance.database;
      final totalSizeResult = await db.rawQuery(
        'SELECT SUM(file_size) as total FROM cached_images',
      );
      final currentTotal = (totalSizeResult.first['total'] as int?) ?? 0;

      if (currentTotal + incomingBytes > maxCacheSizeBytes) {
        final targetToFree =
            (currentTotal + incomingBytes) -
            maxCacheSizeBytes +
            (10 * 1024 * 1024);
        var freed = 0;

        final oldest = await db.query(
          'cached_images',
          orderBy: 'last_accessed_at ASC',
          limit: 100,
        );

        for (final row in oldest) {
          if (freed >= targetToFree) {
            break;
          }
          final localPath = row['local_path'] as String?;
          final size = (row['file_size'] as int?) ?? 0;
          final rowUrl = row['url'] as String;

          onEvictMemory(rowUrl);

          if (localPath != null) {
            final f = File(localPath);
            if (f.existsSync()) {
              try {
                f.deleteSync();
              } catch (_) {}
            }
          }

          await db.delete(
            'cached_images',
            where: 'url = ?',
            whereArgs: [rowUrl],
          );
          freed += size;
        }
      }
    } catch (_) {}
  }

  /// Updates `last_accessed_at` in SQLite for [url].
  static void touchAccessTime(String url, int timestampMs) {
    if (!AppDatabase.instance.isOpen) {
      return;
    }
    AppDatabase.instance.database
        .then((db) {
          return db.update(
            'cached_images',
            {'last_accessed_at': timestampMs},
            where: 'url = ?',
            whereArgs: [url],
          );
        })
        .catchError((_) => 0);
  }

  /// Returns total tracked byte size in `cached_images`.
  static Future<int> getCacheSizeBytes() async {
    if (!AppDatabase.instance.isOpen) {
      return 0;
    }
    try {
      final db = await AppDatabase.instance.database;
      final res = await db.rawQuery(
        'SELECT SUM(file_size) as total FROM cached_images',
      );
      return (res.first['total'] as int?) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Returns total row count in `cached_images`.
  static Future<int> getCachedImageCount() async {
    if (!AppDatabase.instance.isOpen) {
      return 0;
    }
    try {
      final db = await AppDatabase.instance.database;
      final res = await db.rawQuery(
        'SELECT COUNT(*) as count FROM cached_images',
      );
      return (res.first['count'] as int?) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Deletes disk file(s) and SQLite index rows for [url].
  static Future<void> evictUrl(String url) async {
    if (!AppDatabase.instance.isOpen) {
      return;
    }
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.query(
        'cached_images',
        where: 'url = ?',
        whereArgs: [url],
      );
      for (final r in rows) {
        final localPath = r['local_path']?.toString();
        if (localPath != null) {
          final f = File(localPath);
          if (f.existsSync()) {
            try {
              f.deleteSync();
            } catch (_) {}
          }
        }
      }
      await db.delete('cached_images', where: 'url = ?', whereArgs: [url]);
    } catch (_) {}
  }

  /// Truncates the SQLite `cached_images` table.
  static Future<void> clearAll() async {
    if (!AppDatabase.instance.isOpen) {
      return;
    }
    try {
      final db = await AppDatabase.instance.database;
      await db.delete('cached_images');
    } catch (_) {}
  }
}
