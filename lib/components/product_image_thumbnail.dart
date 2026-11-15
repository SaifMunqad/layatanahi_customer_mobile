import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

/// Reusable product thumbnail and image preview component.
///
/// Standardizes product photo presentation across:
/// - Grid Product Cards
/// - Cart item rows
/// - Fly-to-cart parabolic animation
/// - Product Details bottom sheets
///
/// Features:
/// - Smooth image loading with persistent on-device photo caching.
/// - Fallback icon presentation with brand accent color when no URL is provided or loading fails.
/// - Dark/light adaptive placeholder background container (`#131920` in dark mode, `#F3F4F6` in light mode).
/// - Consistent corner rounding with anti-aliasing.
class ProductImageThumbnail extends StatelessWidget {
  /// URL to the remote product image.
  final String? imageUrl;

  /// Fallback icon when the image is absent or encounters a network error.
  final IconData fallbackIcon;

  /// Brand accent color used for fallback icons.
  final Color brandColor;

  /// Fixed width. When omitted, expands to fill available width.
  final double? width;

  /// Fixed height. When omitted, expands to fill available height.
  final double? height;

  /// Corner radius for image clipping. Defaults to 10.0.
  final double borderRadius;

  /// Image BoxFit behavior. Defaults to [BoxFit.cover].
  final BoxFit fit;

  /// Size of fallback icon. Defaults to 24.0.
  final double iconSize;

  const ProductImageThumbnail({
    super.key,
    this.imageUrl,
    this.fallbackIcon = Icons.inventory_2_rounded,
    this.brandColor = Colors.cyan,
    this.width,
    this.height,
    this.borderRadius = 10.0,
    this.fit = BoxFit.cover,
    this.iconSize = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF131920) : Colors.grey.shade100;
    final hasValidUrl = imageUrl != null && imageUrl!.trim().isNotEmpty;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodedWidth = ((width ?? 220.0) * dpr).round().clamp(96, 640);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: bgColor,
        child: hasValidUrl
            ? AppCachedImage(
                imageUrl: imageUrl!.trim(),
                fit: fit,
                width: width,
                height: height,
                cacheWidth: decodedWidth,
                placeholder: Center(
                  child: Icon(fallbackIcon, size: iconSize, color: brandColor.withValues(alpha: 0.4)),
                ),
                errorWidget: Center(
                  child: Icon(fallbackIcon, size: iconSize, color: brandColor),
                ),
              )
            : Center(
                child: Icon(fallbackIcon, size: iconSize, color: brandColor),
              ),
      ),
    );
  }
}
