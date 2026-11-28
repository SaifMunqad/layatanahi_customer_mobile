import 'dart:io';

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

/// Drop-in cached image widget that reads directly from the user's device
/// disk storage, eliminating redownloads and preserving mobile internet data.
class AppCachedImage extends StatefulWidget {
  /// Remote HTTP(S) image URL to fetch and cache on disk.
  final String? imageUrl;

  /// How the image should be inscribed into the space allocated during layout.
  final BoxFit fit;

  /// Optional explicit layout width.
  final double? width;

  /// Optional explicit layout height.
  final double? height;

  /// Optional decoded pixel width hint for memory optimization.
  final int? cacheWidth;

  /// Optional decoded pixel height hint for memory optimization.
  final int? cacheHeight;

  /// Placeholder widget rendered while downloading a non-cached image.
  final Widget? placeholder;

  /// Fallback widget displayed when the URL is empty or fails to load.
  final Widget? errorWidget;

  /// Creates an [AppCachedImage].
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
    final url = ApiConfig.resolveImageUrl(widget.imageUrl);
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

    if (canSetState) {
      setState(() {
        _cachedFile = null;
        _isLoading = true;
      });
    } else {
      _cachedFile = null;
      _isLoading = true;
    }

    AppImageCacheService.instance
        .getOrFetchImageFile(url)
        .then((downloaded) {
          if (!mounted || token != _loadToken) {
            return;
          }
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
        })
        .catchError((_) {
          if (!mounted || token != _loadToken) {
            return;
          }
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
