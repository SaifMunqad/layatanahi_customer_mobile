import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/services/app_image_cache_service.dart';

/// Reusable Seller / Merchant Avatar component.
///
/// Features:
/// - Automatically displays seller network avatar image if URL is valid.
/// - Gracefully falls back to seller initial with brand color tinted background
///   and bold colored initial letter when image is missing or empty.
/// - Configurable radius and accent color.
class SellerAvatar extends StatelessWidget {
  /// Image URL of the seller or store profile.
  final String? imageUrl;

  /// Business/Store name used for extracting fallback initials.
  final String sellerBusiness;

  /// Circle radius. Defaults to 12.0.
  final double radius;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  /// Whether to render as a rounded square instead of a circle.
  final bool isSquare;

  /// Custom border radius when [isSquare] is true.
  final BorderRadius? borderRadius;

  const SellerAvatar({
    super.key,
    this.imageUrl,
    required this.sellerBusiness,
    this.radius = 12.0,
    this.brandColor = Colors.cyan,
    this.isSquare = false,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    final initialLetter = sellerBusiness.trim().isNotEmpty
        ? sellerBusiness.trim()[0].toUpperCase()
        : 'S';

    Widget initialWidget() => Text(
          initialLetter,
          style: TextStyle(
            fontSize: (radius * 0.85).clamp(8.0, 20.0),
            fontWeight: FontWeight.bold,
            color: brandColor,
          ),
        );

    Widget imageOrInitials() {
      if (!hasImage) return initialWidget();

      final decodedSize =
          (radius * 2 * MediaQuery.devicePixelRatioOf(context))
              .round()
              .clamp(36, 160);

      return AppCachedImage(
        imageUrl: imageUrl!.trim(),
        fit: BoxFit.cover,
        cacheWidth: decodedSize,
        placeholder: Center(child: initialWidget()),
        errorWidget: Center(child: initialWidget()),
      );
    }

    if (isSquare) {
      final size = radius * 2;
      final effectiveRadius = borderRadius ?? BorderRadius.circular(radius * 0.4);
      return ClipRRect(
        borderRadius: effectiveRadius,
        child: Container(
          width: size,
          height: size,
          color: brandColor.withValues(alpha: 0.15),
          alignment: Alignment.center,
          child: imageOrInitials(),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: brandColor.withValues(alpha: 0.15),
      child: ClipOval(
        child: SizedBox.expand(child: imageOrInitials()),
      ),
    );
  }
}

/// User profile avatar component supporting both in-memory byte data (e.g. cropped photo)
/// and cached network image URLs or fallback guest initials.
class UserAvatar extends StatelessWidget {
  /// Raw image bytes (from image cropper or local picker).
  final Uint8List? imageBytes;

  /// Optional remote image URL.
  final String? imageUrl;

  /// User display name for fallback initials.
  final String? name;

  /// Radius of the avatar. Defaults to 52.0.
  final double radius;

  /// Brand accent color. Defaults to [Colors.cyan].
  final Color brandColor;

  /// Optional tap handler.
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.imageBytes,
    this.imageUrl,
    this.name,
    this.radius = 52.0,
    this.brandColor = Colors.cyan,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasBytes = imageBytes != null && imageBytes!.isNotEmpty;
    final hasUrl = imageUrl != null && imageUrl!.trim().isNotEmpty;
    final initial = (name != null && name!.trim().isNotEmpty)
        ? name!.trim()[0].toUpperCase()
        : null;

    Widget fallbackWidget() {
      if (initial != null) {
        return Center(
          child: Text(
            initial,
            style: TextStyle(
              fontSize: radius * 0.7,
              fontWeight: FontWeight.bold,
              color: brandColor,
            ),
          ),
        );
      }
      return Center(
        child: Icon(Icons.person_rounded, size: radius, color: brandColor),
      );
    }

    final diameter = radius * 2;
    Widget content;
    if (hasBytes) {
      content = Image.memory(
        imageBytes!,
        width: diameter,
        height: diameter,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallbackWidget(),
      );
    } else if (hasUrl) {
      content = AppCachedImage(
        imageUrl: imageUrl!.trim(),
        width: diameter,
        height: diameter,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        placeholder: fallbackWidget(),
        errorWidget: fallbackWidget(),
      );
    } else {
      content = fallbackWidget();
    }

    Widget avatar = SizedBox(
      width: diameter,
      height: diameter,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: ClipOval(
          child: ColoredBox(
            color: brandColor.withValues(alpha: 0.15),
            child: SizedBox.expand(child: content),
          ),
        ),
      ),
    );

    if (onTap != null) {
      avatar = GestureDetector(
        onTap: onTap,
        child: avatar,
      );
    }

    return avatar;
  }
}
