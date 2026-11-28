import 'dart:math' as math;

import 'package:layatanahi_auth_kit/layatanahi_auth_kit.dart';
import 'package:layatanahi_mobile/services/auth/secure_kv_fallback.dart';

/// Platform secure storage wrapper for persisting the Laravel Sanctum
/// `personal_access_tokens` Bearer token and stable device identifiers.
///
/// Uses `FlutterSecureStorage` (Android Keystore / EncryptedSharedPreferences,
/// iOS Keychain, Linux libsecret) in production and falls back cleanly to
/// `AppDatabase` preferences or in-memory storage on headless hosts or in
/// widget-test environments.
class SecureTokenStorage {
  SecureTokenStorage._();

  /// Shared singleton secure storage facade.
  static final SecureTokenStorage instance = SecureTokenStorage._();

  static const String _tokenKey = 'sanctum_auth_token';
  static const String _deviceNameKey = 'stable_device_name';
  static const String _deviceUuidKey = 'stable_device_uuid';
  static const String _fcmTokenKey = 'customer_fcm_token';
  static const String _pushTokenIdKey = 'customer_push_token_id';
  static const String _accountsRegistryKey = 'mobile_saved_accounts_v1';

  final SecureKvStore _store = SecureKvStore();

  /// Synchronously returns the most recently read or written Sanctum token.
  String? get cachedToken => _store.readCached(_tokenKey);

  /// Stores the Sanctum Bearer [token] (`response.data.token`) in secure storage.
  Future<void> writeToken(String token) async {
    final clean = token.trim();
    if (clean.isEmpty) {
      await deleteToken();
      return;
    }
    await _store.write(_tokenKey, clean);
  }

  /// Reads the stored Sanctum Bearer token from secure storage.
  Future<String?> readToken() => _store.read(_tokenKey);

  /// Deletes the stored Sanctum Bearer token on logout.
  Future<void> deleteToken() => _store.delete(_tokenKey);

  /// Stores a stable, user-friendly [deviceName] (e.g. `Samsung Galaxy S24`).
  Future<void> writeDeviceName(String deviceName) async {
    final clean = deviceName.trim();
    if (clean.isEmpty) {
      return;
    }
    await _store.write(_deviceNameKey, clean);
  }

  /// Reads the persisted stable device name if available.
  Future<String?> readDeviceName() => _store.read(_deviceNameKey);

  /// Synchronously returns the cached stable device UUID if already loaded.
  String? get cachedDeviceUuid => _store.readCached(_deviceUuidKey);

  /// Returns a persisted UUID v4-style identifier unique to this Customer app install.
  Future<String> getOrCreateDeviceUuid() async {
    final existing = await _store.read(_deviceUuidKey);
    if (existing != null) {
      return existing;
    }

    final generated = _generateUuidV4();
    await _store.write(_deviceUuidKey, generated);
    return generated;
  }

  static String _generateUuidV4() {
    final rng = math.Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }

  /// Synchronously returns the cached raw FCM token if available.
  String? get cachedFcmToken => _store.readCached(_fcmTokenKey);

  /// Persists or clears the raw FCM push [token].
  Future<void> writeFcmToken(String? token) async {
    final clean = token?.trim() ?? '';
    if (clean.isEmpty) {
      await _store.delete(_fcmTokenKey);
      return;
    }
    await _store.write(_fcmTokenKey, clean);
  }

  /// Reads the persisted FCM push token, if any.
  Future<String?> readFcmToken() => _store.read(_fcmTokenKey);

  /// Synchronously returns the cached server push-token record ID, if loaded.
  int? get cachedPushTokenId {
    final raw = _store.readCached(_pushTokenIdKey);
    return raw != null ? int.tryParse(raw) : null;
  }

  /// Persists or clears the server-assigned push token record [id].
  Future<void> writePushTokenId(int? id) async {
    if (id == null) {
      await _store.delete(_pushTokenIdKey);
      return;
    }
    await _store.write(_pushTokenIdKey, id.toString());
  }

  /// Reads the server-assigned push token record ID, if persisted.
  Future<int?> readPushTokenId() async {
    final raw = await _store.read(_pushTokenIdKey);
    return raw != null ? int.tryParse(raw) : null;
  }

  /// Reads the serialized JSON registry of saved multi-account profiles.
  Future<String?> readAccountsRegistryRaw() =>
      _store.read(_accountsRegistryKey, trimValue: false);

  /// Persists the serialized JSON registry of saved multi-account profiles.
  Future<void> writeAccountsRegistryRaw(String rawJson) =>
      _store.write(_accountsRegistryKey, rawJson, trimValue: false);

  /// Clears the saved multi-account registry from storage.
  Future<void> clearAccountsRegistryRaw() =>
      _store.delete(_accountsRegistryKey);

  /// Synchronously clears the in-memory token cache (e.g. when resetting auth state).
  void clearMemoryForTesting() {
    _store.clearMemory();
  }
}

/// Persistence adapter for [SavedAccountRegistry] backed by
/// [SecureTokenStorage.instance].
class MobileAccountRegistryStore implements AccountRegistryStore {
  /// Creates a [MobileAccountRegistryStore].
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
