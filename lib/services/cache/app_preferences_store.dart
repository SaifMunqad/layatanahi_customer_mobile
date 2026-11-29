import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight key-value preference and small-state store backed by
/// [SharedPreferencesWithCache] (with an in-memory fallback for headless tests).
///
/// Stores user preferences (`app_language`, `app_calendar_type`, AI chatbot
/// toggles, notification soft-ask state) and small structured payloads such as
/// the shopping cart. Large catalog and order caches belong in `AppCacheStore`.
class AppPreferencesStore {
  AppPreferencesStore._();

  /// Shared singleton instance of [AppPreferencesStore].
  static final AppPreferencesStore instance = AppPreferencesStore._();

  /// Preference key for the manual app language code (`en`, `fa`, `ps`).
  static const String keyAppLanguage = 'app_language';

  /// Preference key for the user's selected calendar system.
  static const String keyAppCalendarType = 'app_calendar_type';

  /// Preference key for the AI chatbot mode (`ask` / `agent`).
  static const String keyChatbotMode = 'customer_chatbot_mode';

  /// Preference key for whether the AI thinking card starts expanded.
  static const String keyChatbotThinkingExpanded =
      'customer_chatbot_thinking_expanded';

  /// Preference flag indicating one-time migration from `layatanahi_v1.db`.
  static const String keyMigratedFromSqliteV1 = 'migrated_from_sqlite_v1';

  /// Key prefix for user/guest persisted shopping cart JSON.
  static const String keyCartItemsPrefix = 'cart_items_v1_';

  /// Key prefix for notification soft-ask prompt status.
  static const String keyNotificationSoftAskPrefix = 'notif_soft_ask_';

  SharedPreferencesWithCache? _prefs;
  Future<void>? _initFuture;
  bool _useMemoryFallback = false;
  final Map<String, Object> _memoryFallback = <String, Object>{};

  /// Whether [AppPreferencesStore] has completed initialization.
  bool get isInitialized => _prefs != null || _useMemoryFallback;

  bool get _isFlutterTest {
    if (kIsWeb) {
      return false;
    }
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  /// Initializes the underlying [SharedPreferencesWithCache] instance.
  ///
  /// Concurrent calls coalesce onto the same future. When running in unit/widget
  /// tests without a registered platform channel, safely falls back to an
  /// in-memory store.
  Future<void> init({bool forceMemoryFallback = false}) {
    if (forceMemoryFallback) {
      _useMemoryFallback = true;
      _prefs = null;
      return Future.value();
    }
    if (isInitialized) {
      return Future.value();
    }
    return _initFuture ??= _performInit().whenComplete(() {
      _initFuture = null;
    });
  }

  Future<void> _performInit() async {
    try {
      _prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(),
      );
      _useMemoryFallback = false;
    } catch (_) {
      if (_isFlutterTest || !_useMemoryFallback) {
        _useMemoryFallback = true;
      }
    }
  }

  /// Resets store state for unit and widget tests using an in-memory map.
  @visibleForTesting
  void resetForTesting({Map<String, Object> initialValues = const {}}) {
    _initFuture = null;
    _prefs = null;
    _useMemoryFallback = true;
    _memoryFallback
      ..clear()
      ..addAll(initialValues);
  }

  /// Returns `true` if [key] is present in the store.
  bool containsKey(String key) {
    if (_prefs != null) {
      return _prefs!.containsKey(key);
    }
    return _memoryFallback.containsKey(key);
  }

  /// Reads a string preference for [key], or `null` if absent.
  String? getString(String key) {
    if (_prefs != null) {
      return _prefs!.getString(key);
    }
    final raw = _memoryFallback[key];
    return raw is String ? raw : null;
  }

  /// Writes a string [value] for [key].
  Future<void> setString(String key, String value) async {
    if (!isInitialized) {
      await init();
    }
    if (_prefs != null) {
      await _prefs!.setString(key, value);
    } else {
      _memoryFallback[key] = value;
    }
  }

  /// Reads a boolean preference for [key], or `null` if absent.
  bool? getBool(String key) {
    if (_prefs != null) {
      return _prefs!.getBool(key);
    }
    final raw = _memoryFallback[key];
    return raw is bool ? raw : null;
  }

  /// Writes a boolean [value] for [key].
  Future<void> setBool(String key, bool value) async {
    if (!isInitialized) {
      await init();
    }
    if (_prefs != null) {
      await _prefs!.setBool(key, value);
    } else {
      _memoryFallback[key] = value;
    }
  }

  /// Reads an integer preference for [key], or `null` if absent.
  int? getInt(String key) {
    if (_prefs != null) {
      return _prefs!.getInt(key);
    }
    final raw = _memoryFallback[key];
    return raw is int ? raw : null;
  }

  /// Writes an integer [value] for [key].
  Future<void> setInt(String key, int value) async {
    if (!isInitialized) {
      await init();
    }
    if (_prefs != null) {
      await _prefs!.setInt(key, value);
    } else {
      _memoryFallback[key] = value;
    }
  }

  /// Reads a JSON-encoded map stored under [key], returning `null` if missing or malformed.
  Map<String, dynamic>? getJsonMap(String key) {
    final raw = getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return null;
  }

  /// Serializes [value] as JSON and writes it under [key].
  Future<void> setJsonMap(String key, Map<String, dynamic> value) =>
      setString(key, jsonEncode(value));

  /// Reads a JSON-encoded list stored under [key], returning `null` if missing or malformed.
  List<dynamic>? getJsonList(String key) {
    final raw = getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return List<dynamic>.from(decoded);
      }
    } catch (_) {}
    return null;
  }

  /// Serializes [value] as JSON and writes it under [key].
  Future<void> setJsonList(String key, List<dynamic> value) =>
      setString(key, jsonEncode(value));

  /// Deletes [key] from preferences storage.
  Future<void> remove(String key) async {
    if (!isInitialized) {
      await init();
    }
    if (_prefs != null) {
      await _prefs!.remove(key);
    } else {
      _memoryFallback.remove(key);
    }
  }

  /// Builds the preference key used to store a user or guest cart.
  static String cartKeyForUser(String? userId) {
    final clean = (userId ?? '').trim();
    return '$keyCartItemsPrefix${clean.isEmpty ? 'guest' : clean}';
  }

  /// Builds the preference key used to track notification soft-ask state.
  static String softAskKeyForUser(String? userId) {
    final clean = (userId ?? '').trim();
    return '$keyNotificationSoftAskPrefix${clean.isEmpty ? 'guest' : clean}';
  }
}
