import 'dart:async';
import 'dart:collection';
import 'dart:io' as io;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file/file.dart' as pf;
import 'package:file/local.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart' as fcm;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

export 'package:layatanahi_mobile/services/image_cache/app_cached_image.dart';

/// [fcm.FileSystem] storing cached image binaries under `<appSupportDir>/layatanahi_image_cache`
/// (or an injected test directory) instead of OS temporary storage so 7-day
/// offline images survive low-storage temp sweeps.
class _AppSupportImageFileSystem implements fcm.FileSystem {
  final Future<io.Directory> Function() _resolveDirectory;
  final pf.FileSystem _localFs = const LocalFileSystem();

  _AppSupportImageFileSystem(this._resolveDirectory);

  @override
  Future<pf.File> createFile(String name) async {
    final dir = await _resolveDirectory();
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return _localFs.directory(dir.path).childFile(name);
  }
}

/// Persistent on-device image caching service powered by `flutter_cache_manager`
/// and `cached_network_image` with a JSON metadata index (`JsonCacheInfoRepository`)
/// — zero SQLite dependency.
///
/// Features:
/// - 7-day offline image retention (`stalePeriod: Duration(days: 7)`).
/// - Object-count cap (`maxNrOfCacheObjects`) and optional byte-budget trim.
/// - Tunes Flutter's in-memory [ImageCache] to keep RAM usage smooth on Android.
class AppImageCacheService {
  AppImageCacheService._();

  /// Shared singleton image cache service.
  static final AppImageCacheService instance = AppImageCacheService._();

  /// Default 7-day offline retention period for cached images.
  static const Duration defaultStalePeriod = Duration(days: 7);

  /// Default maximum number of cached image objects on disk.
  static const int defaultMaxNrOfCacheObjects = 500;

  /// Default Flutter decoded in-memory [ImageCache] item limit.
  static const int defaultMemoryCacheMaxCount = 150;

  /// Default Flutter decoded in-memory [ImageCache] byte limit (80 MB).
  static const int defaultMemoryCacheMaxBytes = 80 * 1024 * 1024;

  static const int _maxSyncMemoryHandles = 500;
  static const String _indexFileName = 'image_cache_index.json';

  io.Directory? _cacheDir;
  fcm.CacheManager? _cacheManager;
  fcm.FileService? _customFileService;
  Future<void>? _initFuture;
  bool _isInitialized = false;

  final LinkedHashMap<String, io.File> _memoryFileCache =
      LinkedHashMap<String, io.File>();

  /// Maximum photo cache size budget in bytes (defaults to 150 MB).
  int maxCacheSizeBytes = 150 * 1024 * 1024;

  /// Maximum number of cached image objects retained by [cacheManager].
  int maxNrOfCacheObjects = defaultMaxNrOfCacheObjects;

  /// Exposes the configured [fcm.BaseCacheManager] for `CachedNetworkImage`.
  fcm.BaseCacheManager get cacheManager {
    if (kIsWeb) {
      return fcm.DefaultCacheManager();
    }
    return _cacheManager ??= _buildCacheManager();
  }

  /// Tunes Flutter's decoded in-memory [ImageCache] limits safely.
  void configureMemoryImageCache({
    int maximumSize = defaultMemoryCacheMaxCount,
    int maximumSizeBytes = defaultMemoryCacheMaxBytes,
  }) {
    try {
      final imageCache = PaintingBinding.instance.imageCache;
      imageCache.maximumSize = maximumSize;
      imageCache.maximumSizeBytes = maximumSizeBytes;
    } catch (_) {
      // Safe no-op when called before Flutter bindings are initialized.
    }
  }

  /// Initializes the image cache directory, JSON-backed `CacheManager`, and
  /// Flutter's in-memory [ImageCache] limits.
  Future<void> init({
    io.Directory? customDirectory,
    fcm.FileService? fileService,
  }) {
    if (customDirectory != null || fileService != null) {
      _initFuture = null;
      _memoryFileCache.clear();
      _customFileService = fileService ?? _customFileService;
      if (customDirectory != null) {
        _cacheDir = customDirectory;
        if (!_cacheDir!.existsSync()) {
          _cacheDir!.createSync(recursive: true);
        }
      }
      _cacheManager = _buildCacheManager();
      _isInitialized = true;
      configureMemoryImageCache();
      return Future.value();
    }

    if (kIsWeb) {
      _isInitialized = true;
      configureMemoryImageCache();
      return Future.value();
    }

    if (_isInitialized && _cacheDir != null && _cacheManager != null) {
      return Future.value();
    }

    return _initFuture ??= _performInit().whenComplete(() {
      _initFuture = null;
    });
  }

  Future<void> _performInit() async {
    if (kIsWeb) {
      _isInitialized = true;
      configureMemoryImageCache();
      return;
    }
    await _resolveCacheDirectory();
    _cacheManager ??= _buildCacheManager();
    _isInitialized = true;
    configureMemoryImageCache();
  }

  Future<io.Directory> _resolveCacheDirectory() async {
    if (_cacheDir != null) {
      if (!_cacheDir!.existsSync()) {
        _cacheDir!.createSync(recursive: true);
      }
      return _cacheDir!;
    }

    try {
      final baseDir = await getApplicationSupportDirectory();
      _cacheDir = io.Directory(p.join(baseDir.path, 'layatanahi_image_cache'));
    } catch (_) {
      _cacheDir = io.Directory.systemTemp.createTempSync(
        'layatanahi_image_cache_',
      );
    }
    if (!_cacheDir!.existsSync()) {
      _cacheDir!.createSync(recursive: true);
    }
    return _cacheDir!;
  }

  fcm.CacheManager _buildCacheManager() {
    final indexPath = _cacheDir != null
        ? p.join(_cacheDir!.path, _indexFileName)
        : null;
    final repo = indexPath != null
        ? fcm.JsonCacheInfoRepository(path: indexPath)
        : fcm.JsonCacheInfoRepository(databaseName: 'layatanahi_image_cache');

    return fcm.CacheManager(
      fcm.Config(
        'layatanahi_image_cache',
        stalePeriod: defaultStalePeriod,
        maxNrOfCacheObjects: maxNrOfCacheObjects,
        repo: repo,
        fileSystem: _AppSupportImageFileSystem(_resolveCacheDirectory),
        fileService: _customFileService ?? fcm.HttpFileService(),
      ),
    );
  }

  /// Resets cache state with a dedicated temp directory and optional mock [fileService] for tests.
  @visibleForTesting
  Future<void> resetForTesting({
    io.Directory? directory,
    fcm.FileService? fileService,
    int maxObjects = defaultMaxNrOfCacheObjects,
    int maxBytes = 150 * 1024 * 1024,
  }) async {
    _initFuture = null;
    _isInitialized = false;
    _memoryFileCache.clear();
    _cacheDir = null;
    _cacheManager = null;
    _customFileService = fileService;
    maxNrOfCacheObjects = maxObjects;
    maxCacheSizeBytes = maxBytes;
    await init(customDirectory: directory, fileService: fileService);
  }

  void _rememberFile(String key, io.File file) {
    _memoryFileCache.remove(key);
    _memoryFileCache[key] = file;
    while (_memoryFileCache.length > _maxSyncMemoryHandles) {
      _memoryFileCache.remove(_memoryFileCache.keys.first);
    }
  }

  String _resolveFileExtension(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.path.isNotEmpty) {
      final last = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
      final dotIndex = last.lastIndexOf('.');
      if (dotIndex != -1 && dotIndex < last.length - 1) {
        final ext = last.substring(dotIndex + 1).toLowerCase();
        if (const ['jpg', 'jpeg', 'png', 'webp', 'gif', 'svg'].contains(ext)) {
          return ext;
        }
      }
    }
    return 'jpg';
  }

  /// Returns a cached [io.File] synchronously if already resolved in memory and present on disk.
  io.File? getCachedFile(String url) {
    if (kIsWeb) {
      return null;
    }
    final key = url.trim();
    if (key.isEmpty) {
      return null;
    }
    final memHit = _memoryFileCache[key];
    if (memHit != null) {
      if (memHit.existsSync() && memHit.lengthSync() > 0) {
        _memoryFileCache.remove(key);
        _memoryFileCache[key] = memHit;
        return memHit;
      }
      _memoryFileCache.remove(key);
    }
    return null;
  }

  /// Looks up a cached file asynchronously from the JSON cache repository without hitting network.
  Future<io.File?> getCachedFileAsync(String url) async {
    if (kIsWeb) {
      return null;
    }
    final key = url.trim();
    if (key.isEmpty) {
      return null;
    }
    await init();
    final syncHit = getCachedFile(key);
    if (syncHit != null) {
      return syncHit;
    }
    try {
      final info = await cacheManager.getFileFromCache(key);
      if (info != null && info.file.existsSync()) {
        final ioFile = io.File(info.file.path);
        _rememberFile(key, ioFile);
        return ioFile;
      }
    } catch (_) {}
    return null;
  }

  /// Retrieves a cached image file or downloads and persists it via [cacheManager].
  Future<io.File?> getOrFetchImageFile(
    String url, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (kIsWeb) {
      return null;
    }
    final key = url.trim();
    if (key.isEmpty) {
      return null;
    }
    await init();

    final cached = await getCachedFileAsync(key);
    if (cached != null) {
      return cached;
    }

    try {
      final file = await cacheManager.getSingleFile(key).timeout(timeout);
      if (file.existsSync() && file.lengthSync() > 0) {
        final ioFile = io.File(file.path);
        _rememberFile(key, ioFile);
        return ioFile;
      }
    } catch (_) {}
    return null;
  }

  /// Manually stores image [bytes] for [url] in the cache manager and enforces [maxCacheSizeBytes].
  Future<io.File?> cacheImageBytes(String url, List<int> bytes) async {
    if (kIsWeb) {
      return null;
    }
    final key = url.trim();
    if (key.isEmpty) {
      return null;
    }
    await init();

    final saved = await cacheManager.putFile(
      key,
      Uint8List.fromList(bytes),
      maxAge: defaultStalePeriod,
      fileExtension: _resolveFileExtension(key),
    );
    final ioFile = io.File(saved.path);
    _rememberFile(key, ioFile);
    await _enforceMaxCacheSizeBytes(keepPath: ioFile.path);
    return ioFile;
  }

  Future<void> _enforceMaxCacheSizeBytes({String? keepPath}) async {
    final dir = _cacheDir;
    if (dir == null || !dir.existsSync()) {
      return;
    }
    final files = <({io.File file, int size, DateTime modified})>[];
    var total = 0;

    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is! io.File) {
          continue;
        }
        final name = p.basename(entity.path);
        if (name == _indexFileName || name.endsWith('.tmp')) {
          continue;
        }
        try {
          final stat = await entity.stat();
          total += stat.size;
          files.add((file: entity, size: stat.size, modified: stat.modified));
        } catch (_) {}
      }

      if (total <= maxCacheSizeBytes) {
        return;
      }

      files.sort((a, b) => a.modified.compareTo(b.modified));
      for (final entry in files) {
        if (total <= maxCacheSizeBytes) {
          break;
        }
        if (keepPath != null && entry.file.path == keepPath) {
          continue;
        }
        try {
          await entry.file.delete();
          total -= entry.size;
          _memoryFileCache.removeWhere((_, f) => f.path == entry.file.path);
        } catch (_) {}
      }
    } catch (_) {}
  }

  /// Returns total disk bytes occupied by cached image binaries (excluding JSON index).
  Future<int> getCacheSizeBytes() async {
    if (kIsWeb) {
      return 0;
    }
    await init();
    final dir = _cacheDir;
    if (dir == null || !dir.existsSync()) {
      return 0;
    }
    var total = 0;
    try {
      for (final entity in dir.listSync(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! io.File) {
          continue;
        }
        final name = p.basename(entity.path);
        if (name == _indexFileName || name.endsWith('.tmp')) {
          continue;
        }
        try {
          total += entity.lengthSync();
        } catch (_) {}
      }
    } catch (_) {}
    return total;
  }

  /// Returns the number of cached image files currently stored on disk.
  Future<int> getCachedImageCount() async {
    if (kIsWeb) {
      return 0;
    }
    await init();
    final dir = _cacheDir;
    if (dir == null || !dir.existsSync()) {
      return 0;
    }
    var count = 0;
    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is! io.File) {
          continue;
        }
        final name = p.basename(entity.path);
        if (name == _indexFileName || name.endsWith('.tmp')) {
          continue;
        }
        count++;
      }
    } catch (_) {}
    return count;
  }

  /// Evicts [url] from both disk cache and Flutter's in-memory [ImageCache].
  Future<void> evictUrl(String url) async {
    if (kIsWeb) {
      return;
    }
    final key = url.trim();
    if (key.isEmpty) {
      return;
    }
    await init();
    _memoryFileCache.remove(key);
    try {
      await CachedNetworkImage.evictFromCache(
        key,
        cacheManager: cacheManager,
      );
    } catch (_) {
      try {
        await cacheManager.removeFile(key);
      } catch (_) {}
    }
  }

  /// Clears all cached image files on disk and Flutter's in-memory [ImageCache].
  Future<void> clearAll() async {
    if (kIsWeb) {
      _memoryFileCache.clear();
      try {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
      } catch (_) {}
      return;
    }
    await init();
    _memoryFileCache.clear();
    try {
      await cacheManager.emptyCache();
    } catch (_) {}
    final dir = _cacheDir;
    if (dir != null && dir.existsSync()) {
      try {
        for (final entity in dir.listSync(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is io.File &&
              p.basename(entity.path) != _indexFileName) {
            try {
              entity.deleteSync();
            } catch (_) {}
          }
        }
      } catch (_) {}
    }
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}
  }
}
