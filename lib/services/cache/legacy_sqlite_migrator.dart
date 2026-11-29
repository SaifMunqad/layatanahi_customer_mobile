import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/services/cache/app_preferences_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Performs a one-time cleanup of orphaned legacy SQLite database files
/// (`layatanahi_v1.db` + `-wal`/`-shm`/`-journal`) and the old
/// `layatanahi_photo_cache/` folder on users upgrading from earlier versions.
///
/// Auth tokens and multi-account sessions are already stored in
/// `FlutterSecureStorage`, so removing the legacy SQLite files reclaims device
/// storage without pulling `sqflite` into the runtime dependency graph.
class LegacySqliteMigrator {
  LegacySqliteMigrator._();

  static const String _legacyDbName = 'layatanahi_v1.db';
  static const List<String> _sqliteSidecarSuffixes = <String>[
    '',
    '-wal',
    '-shm',
    '-journal',
  ];

  /// Runs the one-time legacy cleanup if not already completed.
  ///
  /// Optional [candidateDbDirs] and [candidatePhotoCacheDirs] allow deterministic
  /// verification in tests without relying on platform path channels.
  static Future<bool> migrateAndCleanupIfNeeded({
    List<Directory>? candidateDbDirs,
    List<Directory>? candidatePhotoCacheDirs,
  }) async {
    if (kIsWeb && candidateDbDirs == null && candidatePhotoCacheDirs == null) {
      return false;
    }
    final prefs = AppPreferencesStore.instance;
    if (!prefs.isInitialized) {
      await prefs.init();
    }
    if (prefs.getBool(AppPreferencesStore.keyMigratedFromSqliteV1) == true) {
      return false;
    }

    final dbDirs = candidateDbDirs ?? await _defaultDbDirectories();
    for (final dir in dbDirs) {
      for (final suffix in _sqliteSidecarSuffixes) {
        final dbFile = File(p.join(dir.path, '$_legacyDbName$suffix'));
        await _safeDeleteFile(dbFile);
      }
    }

    final photoDirs =
        candidatePhotoCacheDirs ?? await _defaultLegacyPhotoCacheDirectories();
    for (final dir in photoDirs) {
      await _safeDeleteDirectory(dir);
    }

    await prefs.setBool(AppPreferencesStore.keyMigratedFromSqliteV1, true);
    return true;
  }

  static Future<List<Directory>> _defaultDbDirectories() async {
    final dirs = <Directory>[];
    try {
      final supportDir = await getApplicationSupportDirectory();
      dirs.add(supportDir);
    } catch (_) {}
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      dirs.add(docsDir);
      // Android `getDatabasesPath()` typically points to `<appData>/databases`.
      dirs.add(Directory(p.join(docsDir.parent.path, 'databases')));
    } catch (_) {}
    return dirs;
  }

  static Future<List<Directory>> _defaultLegacyPhotoCacheDirectories() async {
    final dirs = <Directory>[];
    try {
      final supportDir = await getApplicationSupportDirectory();
      dirs.add(Directory(p.join(supportDir.path, 'layatanahi_photo_cache')));
    } catch (_) {}
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      dirs.add(Directory(p.join(docsDir.path, 'layatanahi_photo_cache')));
    } catch (_) {}
    return dirs;
  }

  static Future<void> _safeDeleteFile(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  static Future<void> _safeDeleteDirectory(Directory dir) async {
    try {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
  }
}
