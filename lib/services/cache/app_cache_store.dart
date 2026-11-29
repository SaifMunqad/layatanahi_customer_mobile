import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Freshness state of a cached JSON envelope relative to a [CachePolicy].
enum CacheFreshness {
  /// Within `softTtl`: safe to display immediately without mandatory refresh.
  fresh,

  /// Older than `softTtl` but within `hardTtl` (default 7 days): display
  /// immediately on cold start or offline, and revalidate in the background.
  staleUsable,

  /// Older than `hardTtl`, corrupt, or mismatched version/scope: discard.
  expired,
}

/// Defines soft revalidation and hard offline retention bounds for a cache entry.
class CachePolicy {
  /// Duration after which background revalidation should be triggered.
  final Duration softTtl;

  /// Maximum offline retention window (defaults to 7 days).
  final Duration hardTtl;

  /// Creates a [CachePolicy].
  const CachePolicy({
    required this.softTtl,
    this.hardTtl = AppCacheStore.defaultOfflineRetention,
  });

  /// Default policy for catalog listings (`products`, `categories`, `businesses`, `brands`).
  static const CachePolicy catalog = CachePolicy(
    softTtl: Duration(minutes: 15),
    hardTtl: AppCacheStore.defaultOfflineRetention,
  );

  /// Policy for semi-static filter metadata (`categories`, `brands` filter options).
  static const CachePolicy filterOptions = CachePolicy(
    softTtl: Duration(hours: 6),
    hardTtl: AppCacheStore.defaultOfflineRetention,
  );

  /// Policy for user-specific transactional records (`orders`, `payments`, `notifications`, `addresses`).
  static const CachePolicy userData = CachePolicy(
    softTtl: Duration(minutes: 2),
    hardTtl: AppCacheStore.defaultOfflineRetention,
  );
}

/// Logical partition scope for cached JSON files.
enum CacheScope {
  /// Public or locale-variant storefront data shared across users.
  catalog,

  /// Private user-specific data isolated by `userId`.
  user,
}

/// Versioned envelope persisted to disk by [AppCacheStore].
class CacheEnvelope {
  /// Envelope format version for safe schema evolution.
  final int schemaVersion;

  /// Timestamp when [data] was originally stored from a full response.
  final DateTime cachedAt;

  /// Timestamp when the server last confirmed [data] is valid (full fetch or HTTP 304).
  final DateTime lastValidatedAt;

  /// Locale code associated with this cached payload (e.g., `en`, `fa`, `ps`).
  final String locale;

  /// User partition key (`guest` for catalog/guest scope or canonical user ID).
  final String userId;

  /// Optional HTTP `ETag` header returned by the backend for `If-None-Match`.
  final String? etag;

  /// Arbitrary JSON-compatible payload (`Map<String, dynamic>` or `List<dynamic>`).
  final Object? data;

  /// Creates a [CacheEnvelope].
  const CacheEnvelope({
    required this.schemaVersion,
    required this.cachedAt,
    required this.lastValidatedAt,
    required this.locale,
    required this.userId,
    this.etag,
    required this.data,
  });

  /// Computes [CacheFreshness] against [policy] at [now] (defaults to `DateTime.now()`).
  CacheFreshness freshnessAt(CachePolicy policy, {DateTime? now}) {
    final reference = now ?? DateTime.now().toUtc();
    final age = reference.difference(lastValidatedAt.toUtc());
    if (age.isNegative) {
      return CacheFreshness.fresh;
    }
    if (age > policy.hardTtl) {
      return CacheFreshness.expired;
    }
    if (age > policy.softTtl) {
      return CacheFreshness.staleUsable;
    }
    return CacheFreshness.fresh;
  }

  /// Serializes this envelope to a JSON-compatible map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'schemaVersion': schemaVersion,
    'cachedAt': cachedAt.toUtc().toIso8601String(),
    'lastValidatedAt': lastValidatedAt.toUtc().toIso8601String(),
    'locale': locale,
    'userId': userId,
    if (etag != null && etag!.isNotEmpty) 'etag': etag,
    'data': data,
  };

  /// Attempts to decode a [CacheEnvelope] from raw JSON, returning `null` if invalid.
  static CacheEnvelope? tryFromJson(dynamic raw) {
    if (raw is! Map) {
      return null;
    }
    try {
      final map = Map<String, dynamic>.from(raw);
      final schemaVersion = (map['schemaVersion'] as num?)?.toInt();
      final cachedAtStr = map['cachedAt']?.toString();
      final validatedAtStr = map['lastValidatedAt']?.toString() ?? cachedAtStr;
      final locale = map['locale']?.toString() ?? '';
      final userId = map['userId']?.toString() ?? '';
      if (schemaVersion == null ||
          cachedAtStr == null ||
          validatedAtStr == null ||
          locale.isEmpty ||
          userId.isEmpty) {
        return null;
      }
      final cachedAt = DateTime.tryParse(cachedAtStr)?.toUtc();
      final lastValidatedAt = DateTime.tryParse(validatedAtStr)?.toUtc();
      if (cachedAt == null || lastValidatedAt == null) {
        return null;
      }
      final etagRaw = map['etag']?.toString().trim();
      return CacheEnvelope(
        schemaVersion: schemaVersion,
        cachedAt: cachedAt,
        lastValidatedAt: lastValidatedAt,
        locale: locale,
        userId: userId,
        etag: (etagRaw != null && etagRaw.isNotEmpty) ? etagRaw : null,
        data: map['data'],
      );
    } catch (_) {
      return null;
    }
  }
}

/// Result returned when reading an entry from [AppCacheStore].
class CacheReadResult {
  /// Validated envelope loaded from disk.
  final CacheEnvelope envelope;

  /// Computed freshness relative to the requested [CachePolicy].
  final CacheFreshness freshness;

  /// Creates a [CacheReadResult].
  const CacheReadResult({
    required this.envelope,
    required this.freshness,
  });

  /// Returns `true` when [freshness] requires background revalidation.
  bool get shouldRevalidate => freshness != CacheFreshness.fresh;
}

/// Persistent JSON cache store designed for instant cold-start rendering and
/// up to 7 days of offline retention under `getApplicationSupportDirectory()`.
///
/// Using application support storage prevents Android's temporary cache cleaner
/// from wiping offline storefront data while storage pressure is moderate, while
/// enforcing explicit schema versioning, locale/user isolation, atomic file
/// writes, and automatic pruning of entries older than 7 days.
class AppCacheStore {
  AppCacheStore._();

  /// Shared singleton instance of [AppCacheStore].
  static final AppCacheStore instance = AppCacheStore._();

  /// Current envelope schema version. Increment when persisted formats break.
  static const int currentSchemaVersion = 1;

  /// Default maximum offline retention window (7 days).
  static const Duration defaultOfflineRetention = Duration(days: 7);

  /// Standard catalog & user cache entry keys.
  static const String keyProducts = 'products_p1';
  static const String keyCategories = 'categories_p1';
  static const String keyBusinesses = 'businesses_p1';
  static const String keyBrands = 'brands_p1';
  static const String keyBanners = 'banners';
  static const String keyFilterOptions = 'filter_options';
  static const String keyOrders = 'orders_p1';
  static const String keyPayments = 'payments_p1';
  static const String keyNotifications = 'notifications_p1';
  static const String keyAddresses = 'shipment_addresses';
  static const String keyCustomerProfile = 'customer_profile';

  Directory? _rootDir;
  bool _initialized = false;
  Future<void>? _initFuture;
  int _tempWriteSeq = 0;
  DateTime Function() _nowProvider = () => DateTime.now().toUtc();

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

  /// Root directory holding `catalog/` and `users/` cache partitions.
  Directory? get rootDirectory => _rootDir;

  /// Whether [AppCacheStore] has been initialized.
  bool get isInitialized => _initialized && _rootDir != null;

  /// Current UTC timestamp from the store clock (overrideable in tests).
  DateTime get now => _nowProvider();

  /// Overrides clock provider in unit tests for deterministic TTL testing.
  @visibleForTesting
  void setNowProviderForTesting(DateTime Function()? provider) {
    _nowProvider = provider ?? (() => DateTime.now().toUtc());
  }

  /// Initializes the cache directory (defaults to `<appSupportDir>/app_cache`).
  Future<void> init({Directory? customDirectory}) {
    if (customDirectory != null) {
      _initFuture = null;
      _rootDir = customDirectory;
      if (!_rootDir!.existsSync()) {
        _rootDir!.createSync(recursive: true);
      }
      _initialized = true;
      return Future.value();
    }
    if (isInitialized) {
      return Future.value();
    }
    if (kIsWeb) {
      _initialized = true;
      return Future.value();
    }
    if (_isFlutterTest) {
      _rootDir = Directory.systemTemp.createTempSync('layatanahi_app_cache_');
      _initialized = true;
      return Future.value();
    }
    return _initFuture ??= _performInit().whenComplete(() {
      _initFuture = null;
    });
  }

  Future<void> _performInit() async {
    if (kIsWeb) {
      _initialized = true;
      return;
    }
    try {
      final baseDir = await getApplicationSupportDirectory().timeout(
        const Duration(milliseconds: 500),
      );
      _rootDir = Directory(p.join(baseDir.path, 'app_cache'));
    } catch (_) {
      _rootDir = Directory.systemTemp.createTempSync('layatanahi_app_cache_');
    }
    if (!_rootDir!.existsSync()) {
      _rootDir!.createSync(recursive: true);
    }
    _initialized = true;
  }

  /// Resets the store with a dedicated [directory] for tests.
  @visibleForTesting
  Future<void> resetForTesting({
    Directory? directory,
    DateTime Function()? nowProvider,
  }) async {
    _initFuture = null;
    _initialized = false;
    _rootDir = null;
    setNowProviderForTesting(nowProvider);
    await init(customDirectory: directory);
  }

  String _sanitizeSegment(String raw, {required String fallback}) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return fallback;
    }
    final cleaned = trimmed.replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
    if (cleaned.length <= 48 && cleaned == trimmed) {
      return cleaned;
    }
    final hash = sha256.convert(utf8.encode(trimmed)).toString().substring(0, 12);
    final prefix = cleaned.length > 24 ? cleaned.substring(0, 24) : cleaned;
    return '${prefix}_$hash';
  }

  File _resolveFile({
    required CacheScope scope,
    required String key,
    required String locale,
    String? userId,
  }) {
    final root = _rootDir!;
    final safeLocale = _sanitizeSegment(locale, fallback: 'en');
    final safeKey = _sanitizeSegment(key, fallback: 'entry');
    switch (scope) {
      case CacheScope.catalog:
        return File(p.join(root.path, 'catalog', safeLocale, '$safeKey.json'));
      case CacheScope.user:
        final safeUser = _sanitizeSegment(userId ?? '', fallback: 'guest');
        return File(
          p.join(root.path, 'users', safeUser, safeLocale, '$safeKey.json'),
        );
    }
  }

  /// Reads a cached entry and evaluates its freshness against [policy].
  ///
  /// Returns `null` when absent, corrupted, mismatched in schema/scope, or
  /// older than [CachePolicy.hardTtl] (automatically deleting invalid files).
  Future<CacheReadResult?> read({
    required CacheScope scope,
    required String key,
    required String locale,
    String? userId,
    CachePolicy policy = CachePolicy.catalog,
  }) async {
    await init();
    if (kIsWeb || _rootDir == null) {
      return null;
    }
    final rawLocale = locale.trim().toLowerCase();
    final effectiveLocale = rawLocale.isEmpty ? 'en' : rawLocale;
    final effectiveUser = scope == CacheScope.catalog
        ? 'guest'
        : ((userId?.trim().isNotEmpty ?? false) ? userId!.trim() : 'guest');
    final file = _resolveFile(
      scope: scope,
      key: key,
      locale: effectiveLocale,
      userId: effectiveUser,
    );

    final exists = _isFlutterTest ? file.existsSync() : await file.exists();
    if (!exists) {
      return null;
    }

    try {
      final rawText = _isFlutterTest
          ? file.readAsStringSync()
          : await file.readAsString();
      if (rawText.trim().isEmpty) {
        await _safeDelete(file);
        return null;
      }
      final decoded = jsonDecode(rawText);
      final envelope = CacheEnvelope.tryFromJson(decoded);
      if (envelope == null ||
          envelope.schemaVersion != currentSchemaVersion ||
          envelope.locale != effectiveLocale ||
          envelope.userId != effectiveUser) {
        await _safeDelete(file);
        return null;
      }

      final freshness = envelope.freshnessAt(policy, now: _nowProvider());
      if (freshness == CacheFreshness.expired) {
        await _safeDelete(file);
        return null;
      }

      return CacheReadResult(envelope: envelope, freshness: freshness);
    } catch (_) {
      await _safeDelete(file);
      return null;
    }
  }

  /// Atomically writes [data] wrapped in a versioned [CacheEnvelope].
  Future<CacheEnvelope> write({
    required CacheScope scope,
    required String key,
    required String locale,
    String? userId,
    required Object? data,
    String? etag,
    DateTime? cachedAt,
  }) async {
    await init();
    final now = (cachedAt ?? _nowProvider()).toUtc();
    final normalizedLocale = locale.trim().toLowerCase();
    final effectiveUser = scope == CacheScope.catalog
        ? 'guest'
        : ((userId?.trim().isNotEmpty ?? false) ? userId!.trim() : 'guest');

    final envelope = CacheEnvelope(
      schemaVersion: currentSchemaVersion,
      cachedAt: now,
      lastValidatedAt: now,
      locale: normalizedLocale.isEmpty ? 'en' : normalizedLocale,
      userId: effectiveUser,
      etag: etag?.trim(),
      data: data,
    );

    final file = _rootDir == null || kIsWeb
        ? null
        : _resolveFile(
            scope: scope,
            key: key,
            locale: envelope.locale,
            userId: effectiveUser,
          );
    if (file != null) {
      await _writeAtomic(file, jsonEncode(envelope.toJson()));
    }
    return envelope;
  }

  /// Refreshes `lastValidatedAt` (and optional [etag]) after an HTTP `304 Not Modified`
  /// response while keeping the cached payload and original `cachedAt` intact.
  Future<CacheEnvelope?> touchValidation({
    required CacheScope scope,
    required String key,
    required String locale,
    String? userId,
    String? etag,
  }) async {
    final existing = await read(
      scope: scope,
      key: key,
      locale: locale,
      userId: userId,
      policy: const CachePolicy(
        softTtl: Duration.zero,
        hardTtl: defaultOfflineRetention,
      ),
    );
    if (existing == null) {
      return null;
    }

    final updated = CacheEnvelope(
      schemaVersion: existing.envelope.schemaVersion,
      cachedAt: existing.envelope.cachedAt,
      lastValidatedAt: _nowProvider().toUtc(),
      locale: existing.envelope.locale,
      userId: existing.envelope.userId,
      etag: (etag != null && etag.trim().isNotEmpty)
          ? etag.trim()
          : existing.envelope.etag,
      data: existing.envelope.data,
    );

    final file = _resolveFile(
      scope: scope,
      key: key,
      locale: updated.locale,
      userId: updated.userId,
    );
    await _writeAtomic(file, jsonEncode(updated.toJson()));
    return updated;
  }

  Future<void> _writeAtomic(File target, String content) async {
    final parent = target.parent;
    final tempFile = File(
      '${target.path}.tmp.${_nowProvider().microsecondsSinceEpoch}_${++_tempWriteSeq}',
    );
    if (_isFlutterTest) {
      if (!parent.existsSync()) {
        parent.createSync(recursive: true);
      }
      tempFile.writeAsStringSync(content, flush: true);
      tempFile.renameSync(target.path);
      return;
    }
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    await tempFile.writeAsString(content, flush: true);
    await tempFile.rename(target.path);
  }

  Future<void> _safeDelete(File file) async {
    try {
      if (_isFlutterTest) {
        if (file.existsSync()) {
          file.deleteSync();
        }
        return;
      }
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  /// Deletes a single cached entry matching [scope], [key], [locale], and [userId].
  Future<void> deleteEntry({
    required CacheScope scope,
    required String key,
    required String locale,
    String? userId,
  }) async {
    if (!isInitialized) {
      return;
    }
    final file = _resolveFile(
      scope: scope,
      key: key,
      locale: locale,
      userId: userId,
    );
    await _safeDelete(file);
  }

  /// Synchronously deletes a cached entry if the store is already initialized.
  void deleteEntrySync({
    required CacheScope scope,
    required String key,
    required String locale,
    String? userId,
  }) {
    if (!isInitialized) {
      return;
    }
    try {
      final file = _resolveFile(
        scope: scope,
        key: key,
        locale: locale,
        userId: userId,
      );
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {}
  }

  /// Deletes all user-scoped cached files for [userId] (e.g., on logout or account removal).
  Future<void> clearUserCache(String userId) async {
    if (!isInitialized) {
      return;
    }
    final safeUser = _sanitizeSegment(userId, fallback: 'guest');
    final userDir = Directory(p.join(_rootDir!.path, 'users', safeUser));
    await _safeDeleteDir(userDir);
  }

  /// Deletes cached user partitions across all accounts.
  Future<void> clearAllUsersCache() async {
    if (!isInitialized) {
      return;
    }
    await _safeDeleteDir(Directory(p.join(_rootDir!.path, 'users')));
  }

  /// Deletes catalog cached files (for [locale], or across all locales when omitted).
  Future<void> clearCatalogCache({String? locale}) async {
    if (!isInitialized) {
      return;
    }
    if (locale != null && locale.trim().isNotEmpty) {
      final safeLocale = _sanitizeSegment(locale, fallback: 'en');
      await _safeDeleteDir(
        Directory(p.join(_rootDir!.path, 'catalog', safeLocale)),
      );
      return;
    }
    await _safeDeleteDir(Directory(p.join(_rootDir!.path, 'catalog')));
  }

  /// Clears all cached catalog and user JSON files on disk.
  Future<void> clearAll() async {
    if (!isInitialized) {
      return;
    }
    await _safeDeleteDir(_rootDir!);
    if (!_rootDir!.existsSync()) {
      _rootDir!.createSync(recursive: true);
    }
  }

  Future<void> _safeDeleteDir(Directory dir) async {
    try {
      if (_isFlutterTest) {
        if (dir.existsSync()) {
          dir.deleteSync(recursive: true);
        }
        return;
      }
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
  }

  /// Sweeps all cached JSON files and deletes corrupted, outdated-schema,
  /// orphaned `.tmp.*`, or expired (`> maxAge`) files. Returns deleted file count.
  Future<int> sweepExpired({
    Duration maxAge = defaultOfflineRetention,
  }) async {
    await init();
    if (kIsWeb || _rootDir == null || !_rootDir!.existsSync()) {
      return 0;
    }

    var removed = 0;
    final now = _nowProvider().toUtc();
    try {
      final entities = _isFlutterTest
          ? _rootDir!.listSync(recursive: true, followLinks: false)
          : await _rootDir!.list(recursive: true).toList();
      for (final entity in entities) {
        if (entity is! File) {
          continue;
        }
        if (entity.path.contains('.tmp.')) {
          await _safeDelete(entity);
          removed++;
          continue;
        }
        if (!entity.path.endsWith('.json')) {
          continue;
        }
        try {
          final text = _isFlutterTest
              ? entity.readAsStringSync()
              : await entity.readAsString();
          final envelope = CacheEnvelope.tryFromJson(jsonDecode(text));
          if (envelope == null ||
              envelope.schemaVersion != currentSchemaVersion ||
              now.difference(envelope.lastValidatedAt.toUtc()) > maxAge) {
            await _safeDelete(entity);
            removed++;
          }
        } catch (_) {
          await _safeDelete(entity);
          removed++;
        }
      }
    } catch (_) {}
    return removed;
  }

  /// Computes total on-disk bytes occupied by all JSON cache files.
  Future<int> getTotalSizeBytes() async {
    await init();
    if (kIsWeb || _rootDir == null || !_rootDir!.existsSync()) {
      return 0;
    }
    var total = 0;
    try {
      for (final entity in _rootDir!.listSync(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) {
          try {
            total += entity.lengthSync();
          } catch (_) {}
        }
      }
    } catch (_) {}
    return total;
  }
}
