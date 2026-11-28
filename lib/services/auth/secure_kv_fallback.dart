import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:layatanahi_mobile/services/app_database.dart';

/// Shared tiered key-value persistence backend used by `SecureTokenStorage`.
///
/// Stores entries across an in-memory cache, `FlutterSecureStorage`, and
/// `AppDatabase` SQLite preferences as a headless/Linux fallback.
class SecureKvStore {
  static const Duration _ioTimeout = Duration(milliseconds: 500);

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Map<String, String> _memoryStore = <String, String>{};

  /// Whether the code is running inside `flutter test`.
  bool get isFlutterTest {
    if (kIsWeb) {
      return false;
    }
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  /// Synchronously returns the cached non-empty trimmed value for [key].
  String? readCached(String key) {
    final val = _memoryStore[key]?.trim();
    return (val != null && val.isNotEmpty) ? val : null;
  }

  /// Writes [value] into memory, platform secure storage, and SQLite fallback.
  Future<void> write(String key, String value, {bool trimValue = true}) async {
    final storedVal = trimValue ? value.trim() : value;
    _memoryStore[key] = storedVal;
    if (isFlutterTest) {
      return;
    }
    try {
      await _storage.write(key: key, value: storedVal).timeout(_ioTimeout);
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.savePreference(key, storedVal);
      }
    } catch (_) {}
  }

  /// Reads a non-empty entry for [key] from memory, secure storage, or SQLite.
  Future<String?> read(String key, {bool trimValue = true}) async {
    final inMemory = _memoryStore[key];
    if (inMemory != null && inMemory.trim().isNotEmpty) {
      return trimValue ? inMemory.trim() : inMemory;
    }
    if (isFlutterTest) {
      return null;
    }
    try {
      final stored = await _storage.read(key: key).timeout(_ioTimeout);
      if (stored != null && stored.trim().isNotEmpty) {
        final normalized = trimValue ? stored.trim() : stored;
        _memoryStore[key] = normalized;
        return normalized;
      }
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        final dbValue = await AppDatabase.instance.getPreference(key);
        if (dbValue != null && dbValue.trim().isNotEmpty) {
          final normalized = trimValue ? dbValue.trim() : dbValue;
          _memoryStore[key] = normalized;
          return normalized;
        }
      }
    } catch (_) {}
    return null;
  }

  /// Deletes [key] from memory, secure storage, and SQLite preferences.
  Future<void> delete(String key) async {
    _memoryStore.remove(key);
    if (isFlutterTest) {
      return;
    }
    try {
      await _storage.delete(key: key).timeout(_ioTimeout);
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.savePreference(key, '');
      }
    } catch (_) {}
  }

  /// Clears all cached entries from memory (typically in tests).
  void clearMemory() {
    _memoryStore.clear();
  }
}
