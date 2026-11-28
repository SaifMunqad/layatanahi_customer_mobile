import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/components/product_image_thumbnail.dart';
import 'package:layatanahi_mobile/widgets/skeleton_loading.dart';

export 'package:layatanahi_mobile/layouts/product_detail/variant_summary_card.dart';

/// Shimmer placeholder shown while loading variant details.
class VariantDetailsSkeleton extends StatelessWidget {
  /// Creates a [VariantDetailsSkeleton].
  const VariantDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AspectRatio(
          aspectRatio: 1.0,
          child: ShimmerLoading(
            child: SkeletonBox(
              width: double.infinity,
              height: double.infinity,
              borderRadius: 20,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ShimmerLoading(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 90, height: 12),
                SizedBox(height: 10),
                SkeletonBox(width: double.infinity, height: 20),
                SizedBox(height: 8),
                SkeletonBox(width: 180, height: 14),
                SizedBox(height: 18),
                SkeletonBox(width: 140, height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Retry error state displayed when fetching variant details fails.
class VariantDetailsErrorState extends StatelessWidget {
  /// Error description shown to the user.
  final String message;

  /// Accent color for the retry button.
  final Color brandColor;

  /// Callback triggered when the user taps Retry.
  final VoidCallback onRetry;

  /// Creates a [VariantDetailsErrorState].
  const VariantDetailsErrorState({
    super.key,
    required this.message,
    required this.brandColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64.0),
      child: Column(
        children: [
          Icon(Icons.wifi_off_rounded, size: 54, color: Colors.orange.shade400),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: brandColor,
              foregroundColor: Colors.white,
            ),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/// Photo gallery with selectable thumbnail strip for a product variant.
class VariantImageGallery extends StatelessWidget {
  /// Variant photos to display.
  final List<String> photos;

  /// Fallback image URL shown when [photos] is empty.
  final String? fallbackPhoto;

  /// Index of the currently focused photo.
  final int selectedPhotoIndex;

  /// Accent color for thumbnails and placeholders.
  final Color brandColor;

  /// Whether dark mode is active.
  final bool isDark;

  /// Callback invoked when the user taps a thumbnail index.
  final ValueChanged<int> onSelectPhoto;

  /// Creates a [VariantImageGallery].
  const VariantImageGallery({
    super.key,
    required this.photos,
    this.fallbackPhoto,
    required this.selectedPhotoIndex,
    required this.brandColor,
    required this.isDark,
    required this.onSelectPhoto,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return AspectRatio(
        aspectRatio: 1.0,
        child: ProductImageThumbnail(
          imageUrl: fallbackPhoto,
          brandColor: brandColor,
          borderRadius: 20,
          iconSize: 64,
        ),
      );
    }

    final selected = selectedPhotoIndex.clamp(0, photos.length - 1);
    final ringColor = isDark ? Colors.white : brandColor;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: ProductImageThumbnail(
            imageUrl: photos[selected],
            brandColor: brandColor,
            borderRadius: 20,
            iconSize: 64,
          ),
        ),
        if (photos.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = index == selected;
                return GestureDetector(
                  onTap: () => onSelectPhoto(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? ringColor
                            : (isDark
                                  ? const Color(0xFF2C394A)
                                  : Colors.grey.shade200),
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: ProductImageThumbnail(
                      imageUrl: photos[index],
                      brandColor: brandColor,
                      borderRadius: 9,
                      iconSize: 20,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
