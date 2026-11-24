import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/services/app_database.dart';

/// Platform secure storage wrapper for persisting the Laravel Sanctum
/// `personal_access_tokens` Bearer token and stable device identifier.
///
/// Uses [FlutterSecureStorage] (Android Keystore / EncryptedSharedPreferences,
/// iOS Keychain, Linux libsecret) in production and falls back cleanly to
/// [AppDatabase] preferences or in-memory storage on Linux hosts without
/// `libsecret-1` or in widget-test environments.
class SecureTokenStorage {
  SecureTokenStorage._();
  static final SecureTokenStorage instance = SecureTokenStorage._();

  static const String _tokenKey = 'sanctum_auth_token';
  static const String _deviceNameKey = 'stable_device_name';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Map<String, String> _memoryStore = <String, String>{};

  bool get _isFlutterTest {
    if (kIsWeb) return false;
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  /// Synchronously returns the most recently read or written Sanctum token.
  String? get cachedToken {
    final token = _memoryStore[_tokenKey]?.trim();
    return (token != null && token.isNotEmpty) ? token : null;
  }

  /// Stores the Sanctum Bearer token (`response.data.token`) in platform secure storage.
  Future<void> writeToken(String token) async {
    final clean = token.trim();
    if (clean.isEmpty) {
      await deleteToken();
      return;
    }
    _memoryStore[_tokenKey] = clean;
    if (_isFlutterTest) return;
    try {
      await _storage.write(key: _tokenKey, value: clean).timeout(
            const Duration(milliseconds: 500),
          );
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.savePreference(_tokenKey, clean);
      }
    } catch (_) {}
  }

  /// Reads the stored Sanctum Bearer token from platform secure storage.
  Future<String?> readToken() async {
    final inMemory = _memoryStore[_tokenKey]?.trim();
    if (inMemory != null && inMemory.isNotEmpty) {
      return inMemory;
    }
    if (_isFlutterTest) return null;
    try {
      final stored = await _storage.read(key: _tokenKey).timeout(
            const Duration(milliseconds: 500),
          );
      if (stored != null && stored.trim().isNotEmpty) {
        final clean = stored.trim();
        _memoryStore[_tokenKey] = clean;
        return clean;
      }
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        final dbToken = await AppDatabase.instance.getPreference(_tokenKey);
        if (dbToken != null && dbToken.trim().isNotEmpty) {
          final clean = dbToken.trim();
          _memoryStore[_tokenKey] = clean;
          return clean;
        }
      }
    } catch (_) {}
    return null;
  }

  /// Deletes the stored Sanctum Bearer token from platform secure storage on logout.
  Future<void> deleteToken() async {
    _memoryStore.remove(_tokenKey);
    if (_isFlutterTest) return;
    try {
      await _storage.delete(key: _tokenKey).timeout(
            const Duration(milliseconds: 500),
          );
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.savePreference(_tokenKey, '');
      }
    } catch (_) {}
  }

  /// Stores a stable, user-friendly device name (e.g., `Samsung Galaxy S24` or `iPhone 15 Pro`).
  Future<void> writeDeviceName(String deviceName) async {
    final clean = deviceName.trim();
    if (clean.isEmpty) return;
    _memoryStore[_deviceNameKey] = clean;
    if (_isFlutterTest) return;
    try {
      await _storage.write(key: _deviceNameKey, value: clean).timeout(
            const Duration(milliseconds: 500),
          );
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.savePreference(_deviceNameKey, clean);
      }
    } catch (_) {}
  }

  /// Reads the persisted stable device name if available.
  Future<String?> readDeviceName() async {
    final inMemory = _memoryStore[_deviceNameKey]?.trim();
    if (inMemory != null && inMemory.isNotEmpty) {
      return inMemory;
    }
    if (_isFlutterTest) return null;
    try {
      final stored = await _storage.read(key: _deviceNameKey).timeout(
            const Duration(milliseconds: 500),
          );
      if (stored != null && stored.trim().isNotEmpty) {
        final clean = stored.trim();
        _memoryStore[_deviceNameKey] = clean;
        return clean;
      }
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        final dbName = await AppDatabase.instance.getPreference(_deviceNameKey);
        if (dbName != null && dbName.trim().isNotEmpty) {
          final clean = dbName.trim();
          _memoryStore[_deviceNameKey] = clean;
          return clean;
        }
      }
    } catch (_) {}
    return null;
  }

  static const String _accountsRegistryKey = 'mobile_saved_accounts_v1';

  Future<String?> readAccountsRegistryRaw() async {
    final inMemory = _memoryStore[_accountsRegistryKey];
    if (inMemory != null && inMemory.trim().isNotEmpty) {
      return inMemory;
    }
    if (_isFlutterTest) return null;
    try {
      final stored = await _storage.read(key: _accountsRegistryKey).timeout(
            const Duration(milliseconds: 500),
          );
      if (stored != null && stored.trim().isNotEmpty) {
        _memoryStore[_accountsRegistryKey] = stored;
        return stored;
      }
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        final dbRaw =
            await AppDatabase.instance.getPreference(_accountsRegistryKey);
        if (dbRaw != null && dbRaw.trim().isNotEmpty) {
          _memoryStore[_accountsRegistryKey] = dbRaw;
          return dbRaw;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> writeAccountsRegistryRaw(String rawJson) async {
    _memoryStore[_accountsRegistryKey] = rawJson;
    if (_isFlutterTest) return;
    try {
      await _storage.write(key: _accountsRegistryKey, value: rawJson).timeout(
            const Duration(milliseconds: 500),
          );
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.savePreference(_accountsRegistryKey, rawJson);
      }
    } catch (_) {}
  }

  Future<void> clearAccountsRegistryRaw() async {
    _memoryStore.remove(_accountsRegistryKey);
    if (_isFlutterTest) return;
    try {
      await _storage.delete(key: _accountsRegistryKey).timeout(
            const Duration(milliseconds: 500),
          );
    } catch (_) {}
    try {
      if (AppDatabase.instance.isOpen) {
        await AppDatabase.instance.savePreference(_accountsRegistryKey, '');
      }
    } catch (_) {}
  }

  /// Synchronously clears the in-memory token cache (e.g. when resetting auth state).
  void clearMemoryForTesting() {
    _memoryStore.clear();
  }
}

/// Persistence adapter for [SavedAccountRegistry] backed by
/// [SecureTokenStorage.instance].
class MobileAccountRegistryStore implements AccountRegistryStore {
  const MobileAccountRegistryStore();

  @override
  Future<String?> readRaw() =>
      SecureTokenStorage.instance.readAccountsRegistryRaw();

  @override
  Future<void> writeRaw(String rawJson) =>
      SecureTokenStorage.instance.writeAccountsRegistryRaw(rawJson);

  @override
  Future<void> clearRaw() =>
      SecureTokenStorage.instance.clearAccountsRegistryRaw();
}
