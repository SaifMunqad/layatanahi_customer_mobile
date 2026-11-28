import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/models/business_item.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

/// Circular business logo avatar with persistent disk caching and icon fallback.
class BusinessLogoAvatar extends StatelessWidget {
  /// Business whose [BusinessItem.logoUrl] and fallback [BusinessItem.icon]
  /// are displayed.
  final BusinessItem? business;

  /// Brand accent color used for tinting the fallback icon and backdrop.
  final Color brandColor;

  /// Avatar radius in logical pixels.
  final double radius;

  /// Fallback icon size when no image is available or loading fails.
  final double iconSize;

  /// Creates a [BusinessLogoAvatar].
  const BusinessLogoAvatar({
    super.key,
    required this.business,
    this.brandColor = Colors.cyan,
    required this.radius,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final logoUrl = business?.logoUrl?.trim();
    final fallbackIcon = Icon(
      business?.icon ?? Icons.storefront_rounded,
      color: brandColor,
      size: iconSize,
    );

    if (logoUrl == null || logoUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: brandColor.withValues(alpha: 0.14),
        child: fallbackIcon,
      );
    }

    final decodedSize =
        (radius * 2 * MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(48, 256);

    return CircleAvatar(
      radius: radius,
      backgroundColor: brandColor.withValues(alpha: 0.14),
      child: ClipOval(
        child: SizedBox.expand(
          child: AppCachedImage(
            imageUrl: logoUrl,
            fit: BoxFit.cover,
            cacheWidth: decodedSize,
            placeholder: Center(child: fallbackIcon),
            errorWidget: Center(child: fallbackIcon),
          ),
        ),
      ),
    );
  }
}
