import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:layatanahi_mobile/services/image_cache/image_cache_db_helper.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

export 'package:layatanahi_mobile/services/image_cache/app_cached_image.dart';

/// Permanent on-device photo caching service for Layatanahi.
///
/// Features:
/// - Stores incoming network images directly on device storage to prevent
///   redundant downloads and save internet bandwidth.
/// - In-memory LRU file handle cache to avoid repeated MD5 hashing and disk
///   stat syscalls while scrolling lists and grids.
/// - In-flight download deduplication so concurrent requests share one call.
/// - Dynamic LRU eviction via SQLite when [maxCacheSizeBytes] is exceeded.
class AppImageCacheService {
  AppImageCacheService._();

  /// Shared singleton image cache service.
  static final AppImageCacheService instance = AppImageCacheService._();

  static const int _maxMemoryEntries = 500;
  static const int _touchThrottleMs = 5 * 60 * 1000;

  Directory? _cacheDir;
  bool _isInitialized = false;

  final LinkedHashMap<String, File> _memoryFileCache =
      LinkedHashMap<String, File>();
  final Map<String, Future<File?>> _inFlightFetches = {};
  final Map<String, int> _lastTouchTimes = {};

  /// Maximum photo cache size in bytes (defaults to 150 MB).
  int maxCacheSizeBytes = 150 * 1024 * 1024;

  /// Initializes the photo cache storage directory.
  Future<void> init({Directory? customDirectory}) async {
    if (customDirectory != null) {
      if (_cacheDir?.path != customDirectory.path) {
        _memoryFileCache.clear();
        _lastTouchTimes.clear();
      }
      _cacheDir = customDirectory;
      if (!_cacheDir!.existsSync()) {
        _cacheDir!.createSync(recursive: true);
      }
      _isInitialized = true;
      return;
    }

    if (_isInitialized && _cacheDir != null) {
      return;
    }

    try {
      final Directory baseDir;
      if (!kIsWeb &&
          (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
        baseDir = await getApplicationSupportDirectory();
      } else {
        baseDir = await getApplicationDocumentsDirectory();
      }

      _cacheDir = Directory(p.join(baseDir.path, 'layatanahi_photo_cache'));
      if (!_cacheDir!.existsSync()) {
        _cacheDir!.createSync(recursive: true);
      }
    } catch (_) {
      _cacheDir = Directory.systemTemp.createTempSync(
        'layatanahi_photo_cache_',
      );
    }
    _isInitialized = true;
  }

  String _generateFilename(String url) {
    final hash = md5.convert(utf8.encode(url)).toString();
    var ext = '.jpg';
    final uri = Uri.tryParse(url);
    if (uri != null && uri.path.isNotEmpty) {
      final lastSegment =
          uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
      final dotIndex = lastSegment.lastIndexOf('.');
      if (dotIndex != -1 && dotIndex < lastSegment.length - 1) {
        final parsedExt = lastSegment.substring(dotIndex).toLowerCase();
        if (const [
          '.jpg',
          '.jpeg',
          '.png',
          '.webp',
          '.gif',
          '.svg',
        ].contains(parsedExt)) {
          ext = parsedExt;
        }
      }
    }
    return '$hash$ext';
  }

  void _rememberFile(String key, File file) {
    _memoryFileCache.remove(key);
    _memoryFileCache[key] = file;
    while (_memoryFileCache.length > _maxMemoryEntries) {
      _memoryFileCache.remove(_memoryFileCache.keys.first);
    }
  }

  /// Returns the cached [File] synchronously if it exists on disk, otherwise `null`.
  File? getCachedFile(String url) {
    if (!_isInitialized || _cacheDir == null) {
      return null;
    }
    final key = url.trim();
    if (key.isEmpty) {
      return null;
    }

    final memHit = _memoryFileCache[key];
    if (memHit != null) {
      _memoryFileCache.remove(key);
      _memoryFileCache[key] = memHit;
      _touchAccessTime(key);
      return memHit;
    }

    final filename = _generateFilename(key);
    final file = File(p.join(_cacheDir!.path, filename));
    if (file.existsSync() && file.lengthSync() > 0) {
      _rememberFile(key, file);
      _touchAccessTime(key);
      return file;
    }
    return null;
  }

  /// Retrieves an existing cached image file or downloads and stores it on device storage.
  Future<File?> getOrFetchImageFile(
    String url, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final key = url.trim();
    if (key.isEmpty) {
      return null;
    }
    await init();

    final existing = getCachedFile(key);
    if (existing != null) {
      return existing;
    }

    final inFlight = _inFlightFetches[key];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _downloadAndCache(key, timeout: timeout).whenComplete(() {
      _inFlightFetches.remove(key);
    });
    _inFlightFetches[key] = future;
    return future;
  }

  Future<File?> _downloadAndCache(
    String key, {
    required Duration timeout,
  }) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = timeout;
      final request = await client.getUrl(Uri.parse(key));
      final response = await request.close();

      if (response.statusCode != 200) {
        return null;
      }

      final bytes = await consolidateHttpClientResponseBytes(response);
      if (bytes.isEmpty) {
        return null;
      }

      return await cacheImageBytes(key, bytes);
    } catch (_) {
      return null;
    } finally {
      client?.close();
    }
  }

  /// Manually stores image [bytes] for a [url] into local device storage.
  Future<File?> cacheImageBytes(String url, List<int> bytes) async {
    await init();
    if (_cacheDir == null) {
      return null;
    }

    final key = url.trim();
    if (key.isEmpty) {
      return null;
    }

    final filename = _generateFilename(key);
    final file = File(p.join(_cacheDir!.path, filename));

    await ImageCacheDbHelper.ensureCapacity(
      incomingBytes: bytes.length,
      maxCacheSizeBytes: maxCacheSizeBytes,
      onEvictMemory: (evictedUrl) {
        _memoryFileCache.remove(evictedUrl);
        _lastTouchTimes.remove(evictedUrl);
      },
    );

    await file.writeAsBytes(bytes, flush: true);
    _rememberFile(key, file);

    final now = DateTime.now().millisecondsSinceEpoch;
    _lastTouchTimes[key] = now;
    await ImageCacheDbHelper.upsertEntry(
      url: key,
      localPath: file.path,
      fileSize: bytes.length,
      timestampMs: now,
    );

    return file;
  }

  void _touchAccessTime(String key) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final last = _lastTouchTimes[key];
    if (last != null && (now - last) < _touchThrottleMs) {
      return;
    }
    _lastTouchTimes[key] = now;
    ImageCacheDbHelper.touchAccessTime(key, now);
  }

  /// Returns total disk size of cached images tracked in SQLite (in bytes).
  Future<int> getCacheSizeBytes() => ImageCacheDbHelper.getCacheSizeBytes();

  /// Returns the count of cached images tracked in SQLite.
  Future<int> getCachedImageCount() => ImageCacheDbHelper.getCachedImageCount();

  /// Evicts a specific cached image by its [url] from disk and SQLite.
  Future<void> evictUrl(String url) async {
    await init();
    final key = url.trim();
    _memoryFileCache.remove(key);
    _lastTouchTimes.remove(key);

    if (_cacheDir != null) {
      final diskFile = File(p.join(_cacheDir!.path, _generateFilename(key)));
      if (diskFile.existsSync()) {
        try {
          diskFile.deleteSync();
        } catch (_) {}
      }
    }

    await ImageCacheDbHelper.evictUrl(key);
  }

  /// Clears all cached image files from device disk and SQLite index.
  Future<void> clearAll() async {
    await init();
    _memoryFileCache.clear();
    _lastTouchTimes.clear();
    if (_cacheDir != null && _cacheDir!.existsSync()) {
      try {
        _cacheDir!.deleteSync(recursive: true);
        _cacheDir!.createSync(recursive: true);
      } catch (_) {}
    }
    await ImageCacheDbHelper.clearAll();
  }
}
