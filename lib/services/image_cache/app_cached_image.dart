import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/api/api_models.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

/// Drop-in cached image widget backed by [CachedNetworkImage] and
/// [AppImageCacheService]'s 7-day persistent disk cache + decoded memory sizing.
class AppCachedImage extends StatelessWidget {
  /// Remote HTTP(S) image URL to fetch and cache on disk.
  final String? imageUrl;

  /// How the image should be inscribed into the space allocated during layout.
  final BoxFit fit;

  /// How to align the image within its bounds.
  final Alignment alignment;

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
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.cacheWidth,
    this.cacheHeight,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final url = ApiConfig.resolveImageUrl(imageUrl);
    if (url == null || url.isEmpty) {
      return errorWidget ?? const SizedBox.shrink();
    }

    Widget defaultPlaceholder() =>
        placeholder ??
        Container(
          width: width,
          height: height,
          color: Colors.black12,
          child: const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );

    if (kIsWeb) {
      return Image.network(
        url,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return defaultPlaceholder();
        },
        errorBuilder: (context, _, _) => errorWidget ?? const SizedBox.shrink(),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: AppImageCacheService.instance.cacheManager,
      fit: fit,
      alignment: alignment,
      width: width,
      height: height,
      memCacheWidth: cacheWidth,
      memCacheHeight: cacheHeight,
      fadeInDuration: const Duration(milliseconds: 160),
      fadeOutDuration: const Duration(milliseconds: 120),
      placeholder: (context, _) => defaultPlaceholder(),
      errorWidget: (context, _, _) => errorWidget ?? const SizedBox.shrink(),
    );
  }
}
