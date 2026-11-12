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
/// - Indefinite retention: Cached photos persist indefinitely ("unlimited time")
///   so users can view products, avatars, and stores offline without re-downloading.
/// - Dynamic LRU eviction: Automatically purges oldest/least recently accessed
///   images when new data arrives and cache threshold is exceeded.
/// - Error resilience and transparent fallback.
class AppImageCacheService {
  static final AppImageCacheService instance = AppImageCacheService._();
  AppImageCacheService._();

  Directory? _cacheDir;
  bool _isInitialized = false;

  /// Maximum photo cache size in bytes (defaults to 150 MB).
  int maxCacheSizeBytes = 150 * 1024 * 1024;

  /// Initializes the photo cache storage directory.
  Future<void> init({Directory? customDirectory}) async {
    if (customDirectory != null) {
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
    final hash = md5.convert(utf8.encode(url.trim())).toString();
    String ext = '.jpg';
    final uri = Uri.tryParse(url.trim());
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

  /// Returns the cached [File] synchronously if it exists on disk, otherwise null.
  File? getCachedFile(String url) {
    if (!_isInitialized || _cacheDir == null) return null;
    final filename = _generateFilename(url);
    final file = File(p.join(_cacheDir!.path, filename));
    if (file.existsSync() && file.lengthSync() > 0) {
      _touchAccessTime(url);
      return file;
    }
    return null;
  }

  /// Retrieves an existing cached image file or downloads and stores it on device storage.
  Future<File?> getOrFetchImageFile(String url, {Duration timeout = const Duration(seconds: 15)}) async {
    if (url.trim().isEmpty) return null;
    await init();

    // Check disk cache first (zero internet consumed)
    final existing = getCachedFile(url);
    if (existing != null) {
      return existing;
    }

    // Download from network and cache
    try {
      final client = HttpClient();
      client.connectionTimeout = timeout;
      final request = await client.getUrl(Uri.parse(url.trim()));
      final response = await request.close();

      if (response.statusCode != 200) {
        client.close();
        return null;
      }

      final bytes = await consolidateHttpClientResponseBytes(response);
      client.close();

      if (bytes.isEmpty) return null;

      return await cacheImageBytes(url, bytes);
    } catch (_) {
      return null;
    }
  }

  /// Manually stores image bytes for a URL into local device storage.
  Future<File?> cacheImageBytes(String url, List<int> bytes) async {
    await init();
    if (_cacheDir == null) return null;

    final filename = _generateFilename(url);
    final file = File(p.join(_cacheDir!.path, filename));

    // Ensure capacity by evicting oldest data if necessary
    await _ensureCapacity(bytes.length);

    await file.writeAsBytes(bytes, flush: true);

    // Save/update metadata in SQLite
    try {
      final db = await AppDatabase.instance.database;
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.insert(
        'cached_images',
        {
          'url': url.trim(),
          'local_path': file.path,
          'file_size': bytes.length,
          'cached_at': now,
          'last_accessed_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}

    return file;
  }

  /// Evicts the oldest cached images when total cache size exceeds [maxCacheSizeBytes].
  Future<void> _ensureCapacity(int incomingBytes) async {
    try {
      final db = await AppDatabase.instance.database;
      final totalSizeResult = await db.rawQuery('SELECT SUM(file_size) as total FROM cached_images');
      final currentTotal = (totalSizeResult.first['total'] as int?) ?? 0;

      if (currentTotal + incomingBytes > maxCacheSizeBytes) {
        final targetToFree = (currentTotal + incomingBytes) - maxCacheSizeBytes + (10 * 1024 * 1024); // free 10MB extra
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

  /// Updates last accessed timestamp asynchronously.
  void _touchAccessTime(String url) {
    AppDatabase.instance.database.then((db) {
      final now = DateTime.now().millisecondsSinceEpoch;
      db.update(
        'cached_images',
        {'last_accessed_at': now},
        where: 'url = ?',
        whereArgs: [url.trim()],
      );
    }).catchError((_) {});
  }

  /// Returns total disk size of cached images in bytes.
  Future<int> getCacheSizeBytes() async {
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
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.query('cached_images', where: 'url = ?', whereArgs: [url]);
      for (final r in rows) {
        final filePath = r['file_path']?.toString();
        if (filePath != null) {
          final f = File(filePath);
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

  /// Clears all cached image files from device disk and SQLite index.
  Future<void> clearAll() async {
    await init();
    if (_cacheDir != null && _cacheDir!.existsSync()) {
      try {
        _cacheDir!.deleteSync(recursive: true);
        _cacheDir!.createSync(recursive: true);
      } catch (_) {}
    }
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
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<AppCachedImage> createState() => _AppCachedImageState();
}

class _AppCachedImageState extends State<AppCachedImage> {
  File? _cachedFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant AppCachedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _loadImage();
    }
  }

  void _loadImage() {
    final url = widget.imageUrl?.trim();
    if (url == null || url.isEmpty) {
      setState(() {
        _cachedFile = null;
        _isLoading = false;
      });
      return;
    }

    // Check synchronous disk cache first
    final file = AppImageCacheService.instance.getCachedFile(url);
    if (file != null) {
      setState(() {
        _cachedFile = file;
        _isLoading = false;
      });
      return;
    }

    // Otherwise download in background and save to disk
    setState(() {
      _isLoading = true;
    });

    AppImageCacheService.instance.getOrFetchImageFile(url).then((downloaded) {
      if (!mounted) return;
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
      if (!mounted) return;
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
