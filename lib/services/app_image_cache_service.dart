import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:layatanahi_mobile/services/app_database.dart';

/// Permanent on-device photo caching service for Layatanahi.
///
/// Features:
/// - Stores incoming network images directly on the user's Android device storage
///   to prevent redundant downloads and save internet bandwidth.
/// - In-memory LRU file handle cache + filename hash cache to avoid repeated
///   MD5 computation and disk stat syscalls while scrolling lists/grids.
/// - In-flight download deduplication so identical URLs share one network call.
/// - Dynamic LRU eviction: Automatically purges oldest/least recently accessed
///   images when new data arrives and cache threshold is exceeded.
class AppImageCacheService {
  static final AppImageCacheService instance = AppImageCacheService._();
  AppImageCacheService._();

  static const int _maxMemoryEntries = 500;
  static const int _touchThrottleMs = 5 * 60 * 1000; // 5 minutes

  Directory? _cacheDir;
  bool _isInitialized = false;

  final LinkedHashMap<String, File> _memoryFileCache = LinkedHashMap<String, File>();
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

    if (_isInitialized && _cacheDir != null) return;

    try {
      Directory baseDir;
      if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
        baseDir = await getApplicationSupportDirectory();
      } else {
        baseDir = await getApplicationDocumentsDirectory();
      }

      _cacheDir = Directory(p.join(baseDir.path, 'layatanahi_photo_cache'));
      if (!_cacheDir!.existsSync()) {
        _cacheDir!.createSync(recursive: true);
      }
    } catch (_) {
      _cacheDir = Directory.systemTemp.createTempSync('layatanahi_photo_cache_');
    }
    _isInitialized = true;
  }

  /// Generates a deterministic, filesystem-safe filename from a remote URL.
  String _generateFilename(String url) {
    final hash = md5.convert(utf8.encode(url)).toString();
    String ext = '.jpg';
    final uri = Uri.tryParse(url);
    if (uri != null && uri.path.isNotEmpty) {
      final lastSegment = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
      final dotIndex = lastSegment.lastIndexOf('.');
      if (dotIndex != -1 && dotIndex < lastSegment.length - 1) {
        final parsedExt = lastSegment.substring(dotIndex).toLowerCase();
        if (['.jpg', '.jpeg', '.png', '.webp', '.gif', '.svg'].contains(parsedExt)) {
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

  /// Returns the cached [File] synchronously if it exists on disk, otherwise null.
  File? getCachedFile(String url) {
    if (!_isInitialized || _cacheDir == null) return null;
    final key = url.trim();
    if (key.isEmpty) return null;

    final memHit = _memoryFileCache[key];
    if (memHit != null) {
      // Refresh LRU order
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
    if (key.isEmpty) return null;
    await init();

    // Check synchronous cache first (zero internet consumed)
    final existing = getCachedFile(key);
    if (existing != null) {
      return existing;
    }

    // Coalesce concurrent downloads of the same URL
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
      client = HttpClient();
      client.connectionTimeout = timeout;
      final request = await client.getUrl(Uri.parse(key));
      final response = await request.close();

      if (response.statusCode != 200) {
        return null;
      }

      final bytes = await consolidateHttpClientResponseBytes(response);
      if (bytes.isEmpty) return null;

      return await cacheImageBytes(key, bytes);
    } catch (_) {
      return null;
    } finally {
      client?.close();
    }
  }

  /// Manually stores image bytes for a URL into local device storage.
  Future<File?> cacheImageBytes(String url, List<int> bytes) async {
    await init();
    if (_cacheDir == null) return null;

    final key = url.trim();
    if (key.isEmpty) return null;

    final filename = _generateFilename(key);
    final file = File(p.join(_cacheDir!.path, filename));

    // Ensure capacity by evicting oldest data if necessary
    await _ensureCapacity(bytes.length);

    await file.writeAsBytes(bytes, flush: true);
    _rememberFile(key, file);

    // Save/update metadata in SQLite only when DB is initialized
    if (AppDatabase.instance.isOpen) {
      try {
        final db = await AppDatabase.instance.database;
        final now = DateTime.now().millisecondsSinceEpoch;
        _lastTouchTimes[key] = now;
        await db.insert(
          'cached_images',
          {
            'url': key,
            'local_path': file.path,
            'file_size': bytes.length,
            'cached_at': now,
            'last_accessed_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } catch (_) {}
    }

    return file;
  }

  /// Evicts the oldest cached images when total cache size exceeds [maxCacheSizeBytes].
  Future<void> _ensureCapacity(int incomingBytes) async {
    if (!AppDatabase.instance.isOpen) return;
    try {
      final db = await AppDatabase.instance.database;
      final totalSizeResult =
          await db.rawQuery('SELECT SUM(file_size) as total FROM cached_images');
      final currentTotal = (totalSizeResult.first['total'] as int?) ?? 0;

      if (currentTotal + incomingBytes > maxCacheSizeBytes) {
        final targetToFree =
            (currentTotal + incomingBytes) - maxCacheSizeBytes + (10 * 1024 * 1024);
        int freed = 0;

        // Fetch oldest accessed records (LRU)
        final oldest = await db.query(
          'cached_images',
          orderBy: 'last_accessed_at ASC',
          limit: 100,
        );

        for (final row in oldest) {
          if (freed >= targetToFree) break;
          final localPath = row['local_path'] as String?;
          final size = (row['file_size'] as int?) ?? 0;
          final rowUrl = row['url'] as String;

          _memoryFileCache.remove(rowUrl);
          _lastTouchTimes.remove(rowUrl);

          if (localPath != null) {
            final f = File(localPath);
            if (f.existsSync()) {
              try {
                f.deleteSync();
              } catch (_) {}
            }
          }

          await db.delete('cached_images', where: 'url = ?', whereArgs: [rowUrl]);
          freed += size;
        }
      }
    } catch (_) {}
  }

  /// Updates last accessed timestamp asynchronously (throttled per URL).
  void _touchAccessTime(String key) {
    if (!AppDatabase.instance.isOpen) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final last = _lastTouchTimes[key];
    if (last != null && (now - last) < _touchThrottleMs) {
      return;
    }
    _lastTouchTimes[key] = now;
    AppDatabase.instance.database.then((db) {
      return db.update(
        'cached_images',
        {'last_accessed_at': now},
        where: 'url = ?',
        whereArgs: [key],
      );
    }).catchError((_) => 0);
  }

  /// Returns total disk size of cached images in bytes.
  Future<int> getCacheSizeBytes() async {
    if (!AppDatabase.instance.isOpen) return 0;
    try {
      final db = await AppDatabase.instance.database;
      final res = await db.rawQuery('SELECT SUM(file_size) as total FROM cached_images');
      return (res.first['total'] as int?) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Returns the count of cached images on device.
  Future<int> getCachedImageCount() async {
    if (!AppDatabase.instance.isOpen) return 0;
    try {
      final db = await AppDatabase.instance.database;
      final res = await db.rawQuery('SELECT COUNT(*) as count FROM cached_images');
      return (res.first['count'] as int?) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Evicts a specific cached image by its URL from disk and SQLite.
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

    if (!AppDatabase.instance.isOpen) return;
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.query('cached_images', where: 'url = ?', whereArgs: [key]);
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
      await db.delete('cached_images', where: 'url = ?', whereArgs: [key]);
    } catch (_) {}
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
    if (!AppDatabase.instance.isOpen) return;
    try {
      final db = await AppDatabase.instance.database;
      await db.delete('cached_images');
    } catch (_) {}
  }
}

/// Drop-in cached image widget that reads directly from the user's Android phone
/// disk storage, eliminating redownloads and preserving mobile internet data.
class AppCachedImage extends StatefulWidget {
  final String? imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final int? cacheWidth;
  final int? cacheHeight;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.cacheWidth,
    this.cacheHeight,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<AppCachedImage> createState() => _AppCachedImageState();
}

class _AppCachedImageState extends State<AppCachedImage> {
  File? _cachedFile;
  bool _isLoading = false;
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    _loadImage(canSetState: false);
  }

  @override
  void didUpdateWidget(covariant AppCachedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _loadImage(canSetState: false);
    }
  }

  void _loadImage({required bool canSetState}) {
    final token = ++_loadToken;
    final url = widget.imageUrl?.trim();
    if (url == null || url.isEmpty) {
      if (canSetState) {
        setState(() {
          _cachedFile = null;
          _isLoading = false;
        });
      } else {
        _cachedFile = null;
        _isLoading = false;
      }
      return;
    }

    // Check synchronous disk/memory cache first
    final file = AppImageCacheService.instance.getCachedFile(url);
    if (file != null) {
      if (canSetState) {
        setState(() {
          _cachedFile = file;
          _isLoading = false;
        });
      } else {
        _cachedFile = file;
        _isLoading = false;
      }
      return;
    }

    // Otherwise download in background and save to disk
    if (canSetState) {
      setState(() {
        _cachedFile = null;
        _isLoading = true;
      });
    } else {
      _cachedFile = null;
      _isLoading = true;
    }

    AppImageCacheService.instance.getOrFetchImageFile(url).then((downloaded) {
      if (!mounted || token != _loadToken) return;
      if (downloaded != null && downloaded.existsSync()) {
        setState(() {
          _cachedFile = downloaded;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    }).catchError((_) {
      if (!mounted || token != _loadToken) return;
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cachedFile != null) {
      return Image.file(
        _cachedFile!,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        cacheWidth: widget.cacheWidth,
        cacheHeight: widget.cacheHeight,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) =>
            widget.errorWidget ?? const SizedBox.shrink(),
      );
    }

    if (_isLoading) {
      return widget.placeholder ??
          Container(
            width: widget.width,
            height: widget.height,
            color: Colors.black12,
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
    }

    return widget.errorWidget ?? const SizedBox.shrink();
  }
}
